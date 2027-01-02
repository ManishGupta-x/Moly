package app.moly.delivery;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.Signature;
import java.security.spec.PKCS8EncodedKeySpec;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.Map;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * Pushes to Android phones, through Google (Firebase Cloud Messaging). They say "there is news" and nothing else. Moly on
 * the phone fetches the rest, renews its widgets and writes the notification itself ({@code PushService.kt}), so Google
 * sees no words either.
 */
@Component
class FcmSender implements PushSender {

	private static final Logger log = LoggerFactory.getLogger(FcmSender.class);
	private static final JsonMapper JSON = JsonMapper.shared();

	/** The id of an installation. It comes from a phone and becomes part of a message. */
	private static final Pattern PHONE = Pattern.compile("[A-Za-z0-9_-]{10,200}");
	private static final Pattern PROJECT = Pattern.compile("[a-z][a-z0-9-]{4,40}");
	private static final String SCOPE = "https://www.googleapis.com/auth/firebase.messaging";
	/** Google's pass is good for an hour. */
	private static final Duration PASS = Duration.ofMinutes(50);
	private static final Duration PASS_AT_LEAST = Duration.ofMinutes(5);
	/** A phone that is off or offline hears it when it comes back within a day. */
	private static final Duration WORTH_KNOWING = Duration.ofDays(1);

	private final FcmProperties google;
	private final Clock clock;
	private final HttpClient http;
	private final Account account;
	private String pass;
	private Instant passSince = Instant.MIN;

	@Autowired
	FcmSender(FcmProperties google, Clock clock) {
		this(google, clock, HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build());
	}

	FcmSender(FcmProperties google, Clock clock, HttpClient http) {
		this.google = google;
		this.clock = clock;
		this.http = http;
		this.account = google.on() ? read(google.key()) : null;
		log.info("Pushes to Android phones are {}", google.on() ? "on" : "off: there is no key");
	}

	@Override
	public boolean reaches(Address address) {
		return account != null && (address == Address.ANDROID || address == Address.ANDROID_ALERT);
	}

	@Override
	public Result send(Address address, String token, Instant until) {
		if (!PHONE.matcher(token).matches()) {
			return Result.INVALID_TOKEN;
		}
		var now = clock.instant();
		var seconds = Math.max(0, (until == null ? WORTH_KNOWING : Duration.between(now, until)).toSeconds());
		// Only what ends in a notification may wake a sleeping phone. Google looks at that, and slows down who wakes it for
		// nothing. The newest takes the place of the one before, as long as a phone hasn't got it.
		var alert = address == Address.ANDROID_ALERT;
		var message = Map.of("message", Map.of("fid", token, "data", Map.of(alert ? "notice" : "news", "1"), "android",
				Map.of("priority", alert ? "HIGH" : "NORMAL", "ttl", seconds + "s", "collapse_key", alert ? "notice" : "news")));
		try {
			var pass = pass(now);
			if (pass == null) {
				return Result.REFUSED;
			}
			var answer = http.send(HttpRequest.newBuilder(google.host().resolve("/v1/projects/" + account.project() + "/messages:send"))
					.timeout(Duration.ofSeconds(5)).header("authorization", "Bearer " + pass).header("content-type", "application/json")
					.POST(BodyPublishers.ofString(JSON.writeValueAsString(message))).build(), BodyHandlers.ofString());
			return answer.statusCode() == 200 ? Result.SENT : understand(answer, now);
		} catch (IOException e) {
			log.warn("Google can't be reached: {}", e.getClass().getSimpleName());
			return Result.RETRY;
		} catch (InterruptedException e) {
			Thread.currentThread().interrupt(); // the server stops
			return Result.RETRY;
		}
	}

	private Result understand(HttpResponse<String> answer, Instant now) {
		var status = answer.statusCode();
		var error = parse(answer.body()).path("error");
		var reason = error.path("status").asString("");
		for (var detail : error.path("details")) {
			reason = detail.path("errorCode").asString(reason);
		}
		// Also for an address that never existed. INVALID_ARGUMENT would be about the message, and that is our mistake.
		if (reason.equals("UNREGISTERED")) {
			return Result.INVALID_TOKEN;
		}
		log.warn("Google refused a push: {} {}", status, reason); // never the address
		if (status == 401 && forgetPass(now)) {
			return Result.RETRY;
		}
		return status == 429 || status >= 500 ? Result.RETRY : Result.REFUSED;
	}

	/** The key is exchanged for a pass that Google accepts for an hour. Null if Google doesn't accept the key. */
	private synchronized String pass(Instant now) throws IOException, InterruptedException {
		if (pass != null && now.isBefore(passSince.plus(PASS))) {
			return pass;
		}
		var form = "grant_type=" + URLEncoder.encode("urn:ietf:params:oauth:grant-type:jwt-bearer", StandardCharsets.UTF_8)
				+ "&assertion=" + assertion(now);
		var answer = http.send(HttpRequest.newBuilder(google.auth()).timeout(Duration.ofSeconds(5))
				.header("content-type", "application/x-www-form-urlencoded").POST(BodyPublishers.ofString(form)).build(), BodyHandlers.ofString());
		if (answer.statusCode() >= 500 || answer.statusCode() == 429) {
			throw new IOException("busy");
		}
		var found = parse(answer.body()).path("access_token").asString("");
		if (answer.statusCode() != 200 || found.isEmpty()) {
			log.warn("Google doesn't accept the key: {} {}", answer.statusCode(), parse(answer.body()).path("error").asString(""));
			return null;
		}
		pass = found;
		passSince = now;
		return pass;
	}

	/** False for a pass that is almost new: then another one wouldn't help. */
	private synchronized boolean forgetPass(Instant now) {
		if (pass == null || now.isBefore(passSince.plus(PASS_AT_LEAST))) {
			return false;
		}
		pass = null;
		return true;
	}

	private String assertion(Instant now) {
		try {
			var base64 = Base64.getUrlEncoder().withoutPadding();
			var header = JSON.writeValueAsBytes(Map.of("alg", "RS256", "typ", "JWT"));
			var claims = JSON.writeValueAsBytes(Map.of("iss", account.email(), "scope", SCOPE, "aud", google.auth().toString(),
					"iat", now.getEpochSecond(), "exp", now.plus(Duration.ofHours(1)).getEpochSecond()));
			var text = base64.encodeToString(header) + "." + base64.encodeToString(claims);
			var signature = Signature.getInstance("SHA256withRSA");
			signature.initSign(account.key());
			signature.update(text.getBytes(StandardCharsets.US_ASCII));
			return text + "." + base64.encodeToString(signature.sign());
		} catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}

	private static JsonNode parse(String text) {
		try {
			return JSON.readTree(text);
		} catch (JacksonException e) {
			return JSON.createObjectNode(); // such as a page of a proxy
		}
	}

	private static Account read(String json) {
		try {
			var file = JSON.readTree(json);
			var project = file.path("project_id").asString("");
			var email = file.path("client_email").asString("");
			var bytes = Base64.getMimeDecoder().decode(file.path("private_key").asString("").replaceAll("-----[A-Z ]+-----", ""));
			if (!PROJECT.matcher(project).matches() || email.isEmpty() || bytes.length == 0) {
				throw new IllegalArgumentException();
			}
			return new Account(project, email, KeyFactory.getInstance("RSA").generatePrivate(new PKCS8EncodedKeySpec(bytes)));
		} catch (JacksonException | GeneralSecurityException | IllegalArgumentException e) {
			throw new IllegalStateException("MOLY_FCM_KEY isn't the .json file of a service account"); // without the cause: it might quote the key
		}
	}

	private record Account(String project, String email, PrivateKey key) {

		/** Not the key. */
		@Override
		public String toString() {
			return "Account[" + project + "]";
		}
	}
}
