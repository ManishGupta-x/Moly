package app.moly.delivery;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import app.moly.delivery.PushSender.Address;
import app.moly.delivery.PushSender.Result;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.security.Signature;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.Base64;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

/** What Apple gets to see, checked at the other end of a real HTTP/2 connection. */
class ApnsSenderTest {

	private static final String PHONE = "a1".repeat(32);
	private static final String WIDGET = "b2".repeat(68);
	private static PretendApple apple;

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
	static void open() {
		apple = new PretendApple();
	}

	@AfterAll
	static void close() {
		apple.close();
	}

	@BeforeEach
	void forget() {
		apple.pushes.clear();
	}

	private ApnsSender sender(String host) {
		return new ApnsSender(new ApnsProperties(apple.keyFile(), "KEY4567890", "TEAM567890", "app.moly.moly", URI.create(host)), clock,
				apple.client());
	}

	@Test
	void theAppAndTheWidgetAreToldInAppleWords() {
		var sender = sender(apple.host());
		assertThat(sender.send(Address.IPHONE, PHONE, null)).isEqualTo(Result.SENT);
		assertThat(sender.send(Address.IPHONE_WIDGET, WIDGET, null)).isEqualTo(Result.SENT);

		var app = apple.pushes.get(0);
		assertThat(app.protocol()).isEqualTo("HTTP/2.0");
		assertThat(app.method() + " " + app.path()).isEqualTo("POST /3/device/" + PHONE);
		assertThat(app.headers()).containsEntry("apns-topic", "app.moly.moly").containsEntry("apns-push-type", "background")
				.containsEntry("apns-priority", "5").containsEntry("apns-expiration", String.valueOf(now.plus(Duration.ofDays(1)).getEpochSecond()));
		assertThat(app.body()).as("nothing about anybody").isEqualTo("{\"aps\":{\"content-available\":1}}");

		var widget = apple.pushes.get(1);
		assertThat(widget.path()).isEqualTo("/3/device/" + WIDGET);
		assertThat(widget.headers()).containsEntry("apns-topic", "app.moly.moly.push-type.widgets").containsEntry("apns-push-type", "widgets")
				.doesNotContainKey("apns-priority");
		assertThat(widget.body()).isEqualTo("{\"aps\":{\"content-changed\":true}}");
	}

	@Test
	void aNotificationSaysOnlyThatThereIsSomething() {
		var until = now.plus(Duration.ofHours(1));
		assertThat(sender(apple.host()).send(Address.IPHONE_ALERT, PHONE, until)).isEqualTo(Result.SENT);
		var push = apple.pushes.get(0);
		assertThat(push.path()).isEqualTo("/3/device/" + PHONE);
		assertThat(push.headers()).containsEntry("apns-topic", "app.moly.moly").containsEntry("apns-push-type", "alert")
				.containsEntry("apns-priority", "10").containsEntry("apns-collapse-id", "news")
				.containsEntry("apns-expiration", String.valueOf(until.getEpochSecond()));
		assertThat(push.body()).isEqualTo(
				"{\"aps\":{\"alert\":{\"loc-key\":\"notice_news\"},\"sound\":\"default\",\"mutable-content\":1,\"thread-id\":\"news\"}}");
	}

	@Test
	void thePassIsSignedAndKeptAsLongAsAppleWants() throws Exception {
		var sender = sender(apple.host());
		sender.send(Address.IPHONE, PHONE, null);
		now = now.plus(Duration.ofMinutes(39));
		sender.send(Address.IPHONE, PHONE, null);
		now = now.plus(Duration.ofMinutes(1));
		sender.send(Address.IPHONE, PHONE, null);
		var passes = apple.pushes.stream().map(push -> push.headers().get("authorization").replace("bearer ", "")).toList();
		assertThat(passes.get(1)).isEqualTo(passes.get(0));
		assertThat(passes.get(2)).isNotEqualTo(passes.get(0));

		var parts = passes.get(2).split("\\.");
		assertThat(read(parts[0])).isEqualTo("{\"alg\":\"ES256\",\"kid\":\"KEY4567890\"}");
		assertThat(read(parts[1])).isEqualTo("{\"iss\":\"TEAM567890\",\"iat\":" + now.getEpochSecond() + "}");
		var check = Signature.getInstance("SHA256withECDSAinP1363Format");
		check.initVerify(apple.key().getPublic());
		check.update((parts[0] + "." + parts[1]).getBytes(StandardCharsets.US_ASCII));
		assertThat(check.verify(Base64.getUrlDecoder().decode(parts[2]))).isTrue();
	}

	private static String read(String part) {
		return new String(Base64.getUrlDecoder().decode(part), StandardCharsets.UTF_8);
	}

	@ParameterizedTest
	@CsvSource({ "400, BadDeviceToken, INVALID_TOKEN", "400, DeviceTokenNotForTopic, INVALID_TOKEN", "410, Unregistered, INVALID_TOKEN",
			"410, ExpiredToken, INVALID_TOKEN", "400, BadTopic, REFUSED", "403, InvalidProviderToken, REFUSED",
			"403, BadEnvironmentKeyIdInToken, REFUSED", "403, ExpiredProviderToken, RETRY", "429, TooManyRequests, RETRY",
			"429, TooManyProviderTokenUpdates, RETRY", "500, InternalServerError, RETRY", "503, Shutdown, RETRY" })
	void whatAppleAnswers(int status, String reason, Result expected) {
		apple.answers(status, reason);
		assertThat(sender(apple.host()).send(Address.IPHONE, PHONE, null)).isEqualTo(expected);
	}

	@Test
	void anOldPassIsRenewedButNotTooOften() {
		var sender = sender(apple.host());
		for (var minutes : new int[] { 0, 21, 1 }) {
			now = now.plus(Duration.ofMinutes(minutes));
			apple.answers(403, "ExpiredProviderToken");
			sender.send(Address.IPHONE, PHONE, null);
		}
		var passes = apple.pushes.stream().map(push -> push.headers().get("authorization")).toList();
		assertThat(passes.get(1)).as("too early for a new one").isEqualTo(passes.get(0));
		assertThat(passes.get(2)).isNotEqualTo(passes.get(1));
	}

	@Test
	void nobodyAnswers() {
		assertThat(sender("https://localhost:1").send(Address.IPHONE, PHONE, null)).isEqualTo(Result.RETRY);
	}

	@Test
	void anAddressCannotLeadElsewhere() {
		for (var token : new String[] { "simulator-1234", "../../other", "a1b2?x=" + "a".repeat(20), "" }) {
			assertThat(sender(apple.host()).send(Address.IPHONE, token, null)).isEqualTo(Result.INVALID_TOKEN);
		}
		assertThat(apple.pushes).isEmpty();
	}

	@Test
	void withoutAKeyNobodyIsReached() {
		var host = URI.create(apple.host());
		var off = new ApnsSender(new ApnsProperties("", "", null, "app.moly.moly", host), clock, apple.client());
		assertThat(off.reaches(Address.IPHONE)).isFalse();
		assertThat(off.reaches(Address.IPHONE_WIDGET)).isFalse();
		var on = sender(apple.host());
		assertThat(on.reaches(Address.IPHONE_WIDGET)).isTrue();
		assertThat(on.reaches(Address.ANDROID)).as("that needs Firebase").isFalse();
	}

	@Test
	void halfASettingStopsTheServerAndNeverShowsTheKey() {
		var host = URI.create(apple.host());
		assertThatThrownBy(() -> new ApnsProperties(apple.keyFile(), "KEY4567890", "", "app.moly.moly", host))
				.hasMessageContaining("MOLY_APNS_TEAM_ID").hasMessageNotContaining("PRIVATE");
		assertThatThrownBy(() -> new ApnsProperties("", "KEY4567890", "TEAM567890", "app.moly.moly", host)).hasMessageContaining("MOLY_APNS_KEY");
		var broken = new ApnsProperties("not a key", "KEY4567890", "TEAM567890", "app.moly.moly", host);
		assertThatThrownBy(() -> new ApnsSender(broken, clock, apple.client())).hasMessageContaining("MOLY_APNS_KEY").hasNoCause()
				.hasMessageNotContaining("not a key");
		assertThat(broken.toString()).doesNotContain("not a key");
	}
}
