package app.moly.delivery;

import java.io.IOException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpRequest.BodyPublishers;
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
import java.util.Set;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

/**
 * Pushes through Apple. They say "there is news" and nothing else. The quiet ones show nothing and need nobody's
 * permission, but Apple promises no time: it holds some back, and drops some. The widget goes on asking by itself.
 * A notification comes at once. Its words are on the phone ({@code NoticeService.swift}), so Apple doesn't see them.
 */
@Component
class ApnsSender implements PushSender {

	private static final Logger log = LoggerFactory.getLogger(ApnsSender.class);

	/** An address is a row of hexadecimal digits. It comes from a phone and becomes part of a URL. */
	private static final Pattern TOKEN = Pattern.compile("[0-9a-fA-F]{16,400}");
	private static final Pattern REASON = Pattern.compile("\"reason\"\\s*:\\s*\"(\\w{1,60})\"");
	private static final Set<String> GONE = Set.of("BadDeviceToken", "DeviceTokenNotForTopic", "ExpiredToken", "Unregistered");
	/** Apple wants a new pass every 20 to 60 minutes. */
	private static final Duration PASS = Duration.ofMinutes(40);
	private static final Duration PASS_AT_LEAST = Duration.ofMinutes(20);
	/** A phone that is off or offline hears it when it comes back within a day. */
	private static final Duration WORTH_KNOWING = Duration.ofDays(1);

	private final ApnsProperties apple;
	private final Clock clock;
	private final HttpClient http;
	private final PrivateKey key;
	private String pass;
	private Instant passSince = Instant.MIN;

	@Autowired
	ApnsSender(ApnsProperties apple, Clock clock) {
		this(apple, clock, HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build());
	}

	ApnsSender(ApnsProperties apple, Clock clock, HttpClient http) {
		this.apple = apple;
		this.clock = clock;
		this.http = http;
		this.key = apple.on() ? read(apple.key()) : null;
		log.info("Pushes to iPhones are {}", apple.on() ? "on" : "off: there is no key");
	}

	@Override
	public boolean reaches(Address address) {
		return key != null && address != Address.ANDROID && address != Address.ANDROID_ALERT;
	}

	@Override
	public Result send(Address address, String token, Instant until) {
		if (!TOKEN.matcher(token).matches()) {
			return Result.INVALID_TOKEN; // such as the stand-in that a simulator has
		}
		var request = HttpRequest.newBuilder(apple.host().resolve("/3/device/" + token))
				.version(HttpClient.Version.HTTP_2) // Apple speaks nothing else
				.timeout(Duration.ofSeconds(5))
				.header("authorization", "bearer " + pass())
				.header("apns-expiration", String.valueOf((until == null ? clock.instant().plus(WORTH_KNOWING) : until).getEpochSecond()))
				.header("content-type", "application/json");
		switch (address) {
			case IPHONE_WIDGET -> request.header("apns-topic", apple.topic() + ".push-type.widgets").header("apns-push-type", "widgets")
					.POST(BodyPublishers.ofString("{\"aps\":{\"content-changed\":true}}"));
			case IPHONE_ALERT -> request.header("apns-topic", apple.topic()).header("apns-push-type", "alert").header("apns-priority", "10")
					.header("apns-collapse-id", "news") // the newest takes the place of the one before, so they never pile up
					.POST(BodyPublishers.ofString("""
							{"aps":{"alert":{"loc-key":"notice_news"},"sound":"default","mutable-content":1,"thread-id":"news"}}"""));
			default -> request.header("apns-topic", apple.topic()).header("apns-push-type", "background")
					.header("apns-priority", "5") // the only one that is allowed for a quiet push
					.POST(BodyPublishers.ofString("{\"aps\":{\"content-available\":1}}"));
		}
		try {
			var answer = http.send(request.build(), BodyHandlers.ofString());
			return answer.statusCode() == 200 ? Result.SENT : understand(answer.statusCode(), answer.body());
		} catch (IOException e) {
			log.warn("Apple can't be reached: {}", e.getClass().getSimpleName());
			return Result.RETRY;
		} catch (InterruptedException e) {
			Thread.currentThread().interrupt(); // the server stops
			return Result.RETRY;
		}
	}

	private Result understand(int status, String body) {
		var found = REASON.matcher(body);
		var reason = found.find() ? found.group(1) : "";
		if (status == 410 || GONE.contains(reason)) {
			return Result.INVALID_TOKEN;
		}
		log.warn("Apple refused a push: {} {}", status, reason); // never the address
		if (reason.equals("ExpiredProviderToken")) {
			renewPass();
			return Result.RETRY;
		}
		return status == 429 || status >= 500 ? Result.RETRY : Result.REFUSED;
	}

	/** Shows who is asking: a short text, signed with the key. */
	private synchronized String pass() {
		var now = clock.instant();
		if (pass == null || !now.isBefore(passSince.plus(PASS))) {
			pass = sign("{\"alg\":\"ES256\",\"kid\":\"%s\"}".formatted(apple.keyId()),
					"{\"iss\":\"%s\",\"iat\":%d}".formatted(apple.teamId(), now.getEpochSecond()));
			passSince = now;
		}
		return pass;
	}

	/** Only happens when the clocks disagree. Apple is annoyed by passes that change more often than every 20 minutes. */
	private synchronized void renewPass() {
		if (pass != null && !clock.instant().isBefore(passSince.plus(PASS_AT_LEAST))) {
			pass = null;
		}
	}

	private String sign(String header, String claims) {
		try {
			var base64 = Base64.getUrlEncoder().withoutPadding();
			var text = base64.encodeToString(header.getBytes(StandardCharsets.UTF_8)) + "."
					+ base64.encodeToString(claims.getBytes(StandardCharsets.UTF_8));
			var signature = Signature.getInstance("SHA256withECDSAinP1363Format");
			signature.initSign(key);
			signature.update(text.getBytes(StandardCharsets.US_ASCII));
			return text + "." + base64.encodeToString(signature.sign());
		} catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}

	private static PrivateKey read(String pem) {
		try {
			var bytes = Base64.getMimeDecoder().decode(pem.replaceAll("-----[A-Z ]+-----", ""));
			return KeyFactory.getInstance("EC").generatePrivate(new PKCS8EncodedKeySpec(bytes));
		} catch (GeneralSecurityException | IllegalArgumentException e) {
			throw new IllegalStateException("MOLY_APNS_KEY isn't the .p8 file from Apple"); // without the cause: it might quote the key
		}
	}
}
