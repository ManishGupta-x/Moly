package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import com.sun.net.httpserver.HttpServer;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.Signature;
import java.security.spec.ECGenParameterSpec;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Base64;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springframework.http.HttpMethod;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import tools.jackson.databind.JsonNode;

/** Hearts for an ad: only Google can say that one was watched, and it counts once, now and then, and not too often. */
class AdTest extends ApiTest {

	private static final String OURS = "3285472296";
	private static final int KEY = 1234567;
	private static final AtomicInteger asked = new AtomicInteger();
	private static HttpServer google;
	private static KeyPair key;
	private static KeyPair stranger;
	private static volatile int keyId = KEY;
	private static volatile boolean down;

	@Autowired
	ApplicationContext context;

	private Person mira;

	@BeforeAll
	static void open() throws Exception {
		var generator = KeyPairGenerator.getInstance("EC");
		generator.initialize(new ECGenParameterSpec("secp256r1"));
		key = generator.generateKeyPair();
		stranger = generator.generateKeyPair();
	}

	@AfterAll
	static void close() {
		google.stop(0);
	}

	@DynamicPropertySource
	static void ads(DynamicPropertyRegistry properties) throws Exception {
		google = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
		google.createContext("/keys", exchange -> {
			asked.incrementAndGet();
			var body = "{\"keys\":[{\"keyId\":%d,\"pem\":\"\",\"base64\":\"%s\"}]}"
					.formatted(keyId, Base64.getEncoder().encodeToString(key.getPublic().getEncoded())).getBytes(StandardCharsets.UTF_8);
			exchange.sendResponseHeaders(down ? 500 : 200, body.length);
			exchange.getResponseBody().write(body);
			exchange.close();
		});
		google.createContext("/moved", exchange -> { // as the real address does
			exchange.getResponseHeaders().add("Location", "/keys");
			exchange.sendResponseHeaders(301, -1);
			exchange.close();
		});
		google.start();
		properties.add("moly.ads.on", () -> true);
		properties.add("moly.ads.keys", () -> "http://localhost:" + google.getAddress().getPort() + "/moved");
	}

	@BeforeEach
	void someone() {
		down = false;
		keyId = KEY;
		ReflectionTestUtils.setField(context.getBean("adSignature"), "since", Instant.MIN);
		asked.set(0);
		mira = person("mira");
	}

	@AfterEach
	void everyBalanceIsTheSumOfItsEntries() {
		assertThat(db.sql("""
				select count(*) from wallets w where balance <> (select coalesce(sum(amount), 0) from heart_entries e where e.user_id = w.user_id)""")
				.query(Integer.class).single()).isZero();
	}

	private String announce() {
		return mira.post("/v1/hearts/ads", null).ok().body().get("id").asString();
	}

	private static String message(String unit, String custom) {
		return "ad_network=5450213213286189855&ad_unit=" + unit + (custom == null ? "" : "&custom_data=" + custom)
				+ "&reward_amount=5&reward_item=Hearts&timestamp=1798885000000&transaction_id=" + UUID.randomUUID().toString().replace("-", "");
	}

	private static String signed(String message, KeyPair with) throws Exception {
		var signature = Signature.getInstance("SHA256withECDSA");
		signature.initSign(with.getPrivate());
		signature.update(message.getBytes(StandardCharsets.UTF_8));
		return message + "&signature=" + Base64.getUrlEncoder().withoutPadding().encodeToString(signature.sign()) + "&key_id=" + keyId;
	}

	private int call(String query) throws Exception {
		return mvc.perform(MockMvcRequestBuilders.get(URI.create("/v1/ads/verified" + (query == null ? "" : "?" + query)))).andReturn().getResponse().getStatus();
	}

	private int watched(String id) throws Exception {
		return call(signed(message(OURS, id), key));
	}

	private JsonNode hearts() {
		return mira.get("/v1/hearts").ok().body();
	}

	private String state() {
		var hearts = hearts();
		return hearts.get("balance").asInt() + " Hearts, " + hearts.at("/ad/left").asInt() + " left, "
				+ (hearts.at("/ad/next").isNull() ? "ready" : "waiting");
	}

	@Test
	void anAdEarnsFiveOnceGoogleSaysSo() throws Exception {
		assertThat(state()).isEqualTo("0 Hearts, 3 left, ready");
		assertThat(hearts().at("/ad/reward").asInt()).isEqualTo(5);
		var id = announce();
		assertThat(state()).as("not for asking").isEqualTo("0 Hearts, 3 left, ready");
		assertThat(watched(id)).isEqualTo(200);
		assertThat(state()).isEqualTo("5 Hearts, 2 left, waiting");
		assertThat(watched(id)).as("Google may say it again").isEqualTo(200);
		assertThat(state()).isEqualTo("5 Hearts, 2 left, waiting");
		var entry = mira.get("/v1/hearts/history").ok().body().at("/entries/0");
		assertThat(entry.get("reason").asString() + " " + entry.get("amount").asInt()).isEqualTo("AD 5");
	}

	@Test
	void afterAPauseThereIsAnotherAndThreeADay() throws Exception {
		TestClock.NOW.set(LocalDateTime.parse("2027-03-01T09:00").atZone(ZoneId.of("UTC")).toInstant());
		mira = person("nora");
		for (var i = 1; i <= 3; i++) {
			assertThat(watched(announce())).isEqualTo(200);
			mira.post("/v1/hearts/ads", null).refused(409, "AD_TOO_SOON");
			pass(Duration.ofMinutes(29));
			mira.post("/v1/hearts/ads", null).refused(409, "AD_TOO_SOON");
			pass(Duration.ofMinutes(1));
			mira.refreshed();
		}
		assertThat(state()).isEqualTo("15 Hearts, 0 left, ready");
		mira.post("/v1/hearts/ads", null).refused(409, "AD_TOO_SOON");
		TestClock.NOW.set(LocalDateTime.parse("2027-03-02T00:00").atZone(ZoneId.of("UTC")).toInstant());
		mira.refreshed();
		assertThat(state()).isEqualTo("15 Hearts, 3 left, ready");
	}

	@Test
	void nobodyElseCanSayThatAnAdWasWatched() throws Exception {
		var id = announce();
		var right = signed(message(OURS, id), key);
		assertThat(call(null)).isEqualTo(403);
		assertThat(call(message(OURS, id))).isEqualTo(403);
		assertThat(call(signed(message(OURS, id), stranger))).isEqualTo(403);
		assertThat(call(right.replace("reward_amount=5", "reward_amount=6"))).isEqualTo(403);
		assertThat(call(right + "&custom_data=" + id)).isEqualTo(403);
		assertThat(call(right.replaceAll("signature=[^&]+", "signature=AAAA"))).isEqualTo(403);
		assertThat(call(right.replace("key_id=" + keyId, "key_id=99"))).isEqualTo(403);
		assertThat(state()).isEqualTo("0 Hearts, 3 left, ready");
		assertThat(call(right)).isEqualTo(200);
		assertThat(state()).isEqualTo("5 Hearts, 2 left, waiting");
	}

	@Test
	void anAdInSomebodyElsesAppIsWorthNothingHere() throws Exception {
		var id = announce();
		assertThat(call(signed(message("9999999999", id), key))).isEqualTo(200);
		assertThat(state()).isEqualTo("0 Hearts, 3 left, ready");
		assertThat(call(signed(message("ca-app-pub-1/" + OURS, id), key))).as("with and without the account in front").isEqualTo(200);
		assertThat(state()).isEqualTo("5 Hearts, 2 left, waiting");
	}

	@Test
	void tryingItOutAtAdMobIsFineAndEarnsNothing() throws Exception {
		for (var custom : new String[] { null, "hello", UUID.randomUUID().toString() }) {
			assertThat(call(signed(message(OURS, custom), key))).isEqualTo(200);
		}
		assertThat(db.sql("select count(*) from heart_entries").query(Integer.class).single()).isZero();
	}

	@Test
	void onlyOneIsOpenAndItDoesNotStayOpenForever() throws Exception {
		var first = announce();
		assertThat(announce()).as("they can't be collected").isEqualTo(first);
		pass(Duration.ofMinutes(31));
		mira.refreshed();
		var second = announce();
		assertThat(second).isNotEqualTo(first);
		pass(Duration.ofMinutes(30));
		assertThat(watched(first)).isEqualTo(200);
		mira.refreshed();
		assertThat(state()).as("an hour later it is too late").isEqualTo("0 Hearts, 3 left, ready");
		assertThat(watched(second)).isEqualTo(200);
		assertThat(state()).isEqualTo("5 Hearts, 2 left, waiting");
	}

	@Test
	void theKeysAreKeptForADayAndAskedForAgainWhenThereIsANewOne() throws Exception {
		call(signed(message(OURS, null), key));
		call(signed(message(OURS, null), key));
		assertThat(asked).hasValue(1);
		keyId = KEY + 1;
		assertThat(call(signed(message(OURS, null), key))).as("made-up numbers don't ask each time").isEqualTo(403);
		assertThat(asked).hasValue(1);
		pass(Duration.ofMinutes(1));
		assertThat(call(signed(message(OURS, null), key))).isEqualTo(200);
		assertThat(asked).hasValue(2);
		pass(Duration.ofHours(20));
		call(signed(message(OURS, null), key));
		assertThat(asked).hasValue(3);
	}

	@Test
	void whileTheKeysCannotBeReadGoogleIsAskedToComeAgain() throws Exception {
		down = true;
		var id = announce();
		assertThat(watched(id)).isEqualTo(503);
		down = false;
		assertThat(watched(id)).isEqualTo(200);
		assertThat(state()).isEqualTo("5 Hearts, 2 left, waiting");
	}

	@Test
	void nothingIsKeptOfSomeoneWhoLeaves() throws Exception {
		var id = announce();
		db.sql("delete from users").update();
		assertThat(watched(id)).isEqualTo(200);
		assertThat(db.sql("select count(*) from ad_watches").query(Integer.class).single()).isZero();
	}

	@Test
	void aWidgetCannotAnnounceOne() {
		var token = mira.post("/v1/me/widget-token", null);
		if (token.status() == 200) {
			call(HttpMethod.POST, "/v1/hearts/ads", token.body().get("token").asString(), null, null).refused(403, "FORBIDDEN");
		}
	}
}
