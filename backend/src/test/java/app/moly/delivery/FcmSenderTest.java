package app.moly.delivery;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import app.moly.delivery.PushSender.Address;
import app.moly.delivery.PushSender.Result;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.URI;
import java.net.URLDecoder;
import java.net.http.HttpClient;
import java.nio.charset.StandardCharsets;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.Signature;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.ArrayDeque;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.Queue;
import java.util.concurrent.CopyOnWriteArrayList;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** What Google gets to see, checked at the other end of a real connection. */
class FcmSenderTest {

	private static final String PHONE = "cXk3_fR9TkW-a1b2c3d4e5";
	private static final JsonMapper JSON = JsonMapper.shared();
	private static HttpServer google;
	private static KeyPair key;

	private record Call(String path, String pass, String body) {
		JsonNode json() {
			return JSON.readTree(body);
		}
	}

	private record Reply(int status, String body) {
	}

	private static final List<Call> passes = new CopyOnWriteArrayList<>();
	private static final List<Call> pushes = new CopyOnWriteArrayList<>();
	private static final Queue<Reply> passReplies = new ArrayDeque<>();
	private static final Queue<Reply> pushReplies = new ArrayDeque<>();

	private Instant now = Instant.parse("2027-01-02T10:00:00Z");
	private final Clock clock = new Clock() {
		@Override
		public ZoneId getZone() {
			return ZoneOffset.UTC;
		}

		@Override
		public Clock withZone(ZoneId zone) {
			return this;
		}

		@Override
		public Instant instant() {
			return now;
		}
	};

	@BeforeAll
	static void open() throws Exception {
		var generator = KeyPairGenerator.getInstance("RSA");
		generator.initialize(2048);
		key = generator.generateKeyPair();
		google = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
		google.createContext("/token", exchange -> {
			passes.add(read(exchange));
			answer(exchange, passReplies, "{\"access_token\":\"pass-" + passes.size() + "\",\"expires_in\":3599,\"token_type\":\"Bearer\"}");
		});
		google.createContext("/v1/", exchange -> {
			pushes.add(read(exchange));
			answer(exchange, pushReplies, "{\"name\":\"projects/moly-test/messages/1\"}");
		});
		google.start();
	}

	private static Call read(HttpExchange exchange) throws IOException {
		return new Call(exchange.getRequestMethod() + " " + exchange.getRequestURI(), exchange.getRequestHeaders().getFirst("authorization"),
				new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8));
	}

	private static void answer(HttpExchange exchange, Queue<Reply> replies, String otherwise) throws IOException {
		var reply = replies.isEmpty() ? new Reply(200, otherwise) : replies.poll();
		var bytes = reply.body().getBytes(StandardCharsets.UTF_8);
		exchange.sendResponseHeaders(reply.status(), bytes.length);
		exchange.getResponseBody().write(bytes);
		exchange.close();
	}

	@AfterAll
	static void close() {
		google.stop(0);
	}

	@BeforeEach
	void forget() {
		List.of(passes, pushes, passReplies, pushReplies).forEach(java.util.Collection::clear);
	}

	private static String host() {
		return "http://localhost:" + google.getAddress().getPort();
	}

	/** Like the file from the Firebase project. */
	private static String file(String project) {
		var pem = "-----BEGIN PRIVATE KEY-----\n" + Base64.getMimeEncoder(64, new byte[] { '\n' }).encodeToString(key.getPrivate().getEncoded())
				+ "\n-----END PRIVATE KEY-----\n";
		return JSON.writeValueAsString(Map.of("type", "service_account", "project_id", project, "private_key", pem,
				"client_email", "pushes@moly-test.iam.gserviceaccount.com", "token_uri", "https://elsewhere.example/token"));
	}

	private static FcmProperties settings(String file, String host) {
		return new FcmProperties(file, URI.create(host), URI.create(host + "/token"));
	}

	private FcmSender sender() {
		return new FcmSender(settings(file("moly-test"), host()), clock, HttpClient.newHttpClient());
	}

	@Test
	void aQuietPushSaysNothingAndWakesNobody() {
		assertThat(sender().send(Address.ANDROID, PHONE, null)).isEqualTo(Result.SENT);
		var push = pushes.getFirst();
		assertThat(push.path()).isEqualTo("POST /v1/projects/moly-test/messages:send");
		assertThat(push.pass()).isEqualTo("Bearer pass-1");
		assertThat(push.json()).as("nothing about anybody").isEqualTo(JSON.readTree("""
				{"message":{"fid":"%s","data":{"news":"1"},"android":{"priority":"NORMAL","ttl":"86400s","collapse_key":"news"}}}"""
				.formatted(PHONE)));
	}

	@Test
	void aNotificationComesAtOnceAndStillSaysNothing() {
		assertThat(sender().send(Address.ANDROID_ALERT, PHONE, now.plus(Duration.ofHours(1)))).isEqualTo(Result.SENT);
		assertThat(pushes.getFirst().json()).isEqualTo(JSON.readTree("""
				{"message":{"fid":"%s","data":{"notice":"1"},"android":{"priority":"HIGH","ttl":"3600s","collapse_key":"notice"}}}"""
				.formatted(PHONE)));
	}

	@Test
	void thePassIsAskedForWithTheKeyAndKeptForAlmostAnHour() throws Exception {
		var sender = sender();
		sender.send(Address.ANDROID, PHONE, null);
		now = now.plus(Duration.ofMinutes(49));
		sender.send(Address.ANDROID, PHONE, null);
		assertThat(passes).hasSize(1);
		now = now.plus(Duration.ofMinutes(1));
		sender.send(Address.ANDROID, PHONE, null);
		assertThat(passes).hasSize(2);
		assertThat(pushes).extracting(Call::pass).containsExactly("Bearer pass-1", "Bearer pass-1", "Bearer pass-2");

		var form = URLDecoder.decode(passes.getLast().body(), StandardCharsets.UTF_8);
		assertThat(form).startsWith("grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=");
		var parts = form.substring(form.indexOf("assertion=") + 10).split("\\.");
		assertThat(JSON.readTree(Base64.getUrlDecoder().decode(parts[0]))).isEqualTo(JSON.readTree("{\"alg\":\"RS256\",\"typ\":\"JWT\"}"));
		var claims = JSON.readTree(Base64.getUrlDecoder().decode(parts[1]));
		assertThat(claims.path("iss").asString()).isEqualTo("pushes@moly-test.iam.gserviceaccount.com");
		assertThat(claims.path("scope").asString()).as("may send, and nothing else").isEqualTo("https://www.googleapis.com/auth/firebase.messaging");
		assertThat(claims.path("aud").asString()).as("not where the file says").isEqualTo(host() + "/token");
		assertThat(claims.path("iat").asLong()).isEqualTo(now.getEpochSecond());
		assertThat(claims.path("exp").asLong()).isEqualTo(now.getEpochSecond() + 3600);
		var check = Signature.getInstance("SHA256withRSA");
		check.initVerify(key.getPublic());
		check.update((parts[0] + "." + parts[1]).getBytes(StandardCharsets.US_ASCII));
		assertThat(check.verify(Base64.getUrlDecoder().decode(parts[2]))).isTrue();
	}

	@ParameterizedTest
	@CsvSource({ "404, UNREGISTERED, INVALID_TOKEN", "400, INVALID_ARGUMENT, REFUSED", "403, SENDER_ID_MISMATCH, REFUSED",
			"401, THIRD_PARTY_AUTH_ERROR, REFUSED", "429, QUOTA_EXCEEDED, RETRY", "500, INTERNAL, RETRY", "503, UNAVAILABLE, RETRY" })
	void whatGoogleAnswers(int status, String reason, Result expected) {
		pushReplies.add(new Reply(status, """
				{"error":{"code":%d,"message":"no","status":"SOMETHING","details":[
				  {"@type":"type.googleapis.com/google.firebase.fcm.v1.FcmError","errorCode":"%s"}]}}""".formatted(status, reason)));
		assertThat(sender().send(Address.ANDROID, PHONE, null)).isEqualTo(expected);
	}

	@Test
	void aPassThatEndedEarlyIsRenewed() {
		var sender = sender();
		sender.send(Address.ANDROID, PHONE, null);
		pushReplies.add(new Reply(401, "{\"error\":{\"code\":401,\"status\":\"UNAUTHENTICATED\"}}"));
		assertThat(sender.send(Address.ANDROID, PHONE, null)).as("it is new, so it isn't the pass").isEqualTo(Result.REFUSED);
		now = now.plus(Duration.ofMinutes(5));
		pushReplies.add(new Reply(401, "{\"error\":{\"code\":401,\"status\":\"UNAUTHENTICATED\"}}"));
		assertThat(sender.send(Address.ANDROID, PHONE, null)).isEqualTo(Result.RETRY);
		assertThat(sender.send(Address.ANDROID, PHONE, null)).isEqualTo(Result.SENT);
		assertThat(passes).hasSize(2);
	}

	@Test
	void aKeyThatGoogleDoesNotKnow() {
		passReplies.add(new Reply(400, "{\"error\":\"invalid_grant\",\"error_description\":\"Invalid JWT Signature.\"}"));
		assertThat(sender().send(Address.ANDROID, PHONE, null)).isEqualTo(Result.REFUSED);
		passReplies.add(new Reply(503, "<html>"));
		assertThat(sender().send(Address.ANDROID, PHONE, null)).isEqualTo(Result.RETRY);
		assertThat(pushes).isEmpty();
	}

	@Test
	void nobodyAnswers() {
		var sender = new FcmSender(settings(file("moly-test"), "http://localhost:1"), clock, HttpClient.newHttpClient());
		assertThat(sender.send(Address.ANDROID, PHONE, null)).isEqualTo(Result.RETRY);
		pushReplies.add(new Reply(502, "<html>not JSON</html>"));
		assertThat(sender().send(Address.ANDROID, PHONE, null)).isEqualTo(Result.RETRY);
	}

	@Test
	void anAddressCannotBecomeMoreThanOne() {
		for (var token : new String[] { "", "short", PHONE + "\",\"topic\":\"all", "../../other-project", "a b".repeat(8) }) {
			assertThat(sender().send(Address.ANDROID, token, null)).isEqualTo(Result.INVALID_TOKEN);
		}
		assertThat(pushes).isEmpty();
	}

	@Test
	void withoutAKeyNobodyIsReached() {
		var off = new FcmSender(settings(" \n", host()), clock, HttpClient.newHttpClient());
		assertThat(off.reaches(Address.ANDROID)).isFalse();
		assertThat(off.reaches(Address.ANDROID_ALERT)).isFalse();
		assertThat(sender().reaches(Address.ANDROID)).isTrue();
		assertThat(sender().reaches(Address.ANDROID_ALERT)).isTrue();
		assertThat(sender().reaches(Address.IPHONE)).as("that is Apple's").isFalse();
	}

	@Test
	void aWrongFileStopsTheServerAndIsNeverShown() {
		for (var file : new String[] { "not a key", "{}", file("../other"), file("moly-test").replaceFirst("MII", "") }) {
			assertThatThrownBy(() -> new FcmSender(settings(file, host()), clock, HttpClient.newHttpClient()))
					.hasMessage("MOLY_FCM_KEY isn't the .json file of a service account").hasNoCause();
		}
		assertThat(settings(file("moly-test"), host()).toString()).isEqualTo("FcmProperties[on]");
	}
}
