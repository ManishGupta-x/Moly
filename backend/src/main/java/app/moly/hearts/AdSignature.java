package app.moly.hearts;

import app.moly.common.ApiException;
import java.io.IOException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse.BodyHandlers;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.Signature;
import java.security.spec.X509EncodedKeySpec;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.json.JsonMapper;

/**
 * Whether it was really Google that says that an ad was watched. Anybody can call the address, but only Google can sign.
 * https://developers.google.com/admob/android/ssv
 */
@Component
class AdSignature {

	private static final Logger log = LoggerFactory.getLogger(AdSignature.class);

	/** Both always come last, in this order. What stands before them is what was signed. */
	private static final Pattern SIGNED = Pattern.compile("(.{1,4000})&signature=([A-Za-z0-9_-]{1,400}={0,2})&key_id=(\\d{1,18})");
	/** Google changes its keys, and allows nobody to keep them for longer than a day. */
	private static final Duration KEEP = Duration.ofHours(20);
	/** So that made-up key numbers don't make us ask Google each time. */
	private static final Duration ASK_AGAIN = Duration.ofMinutes(1);

	private final AdProperties ads;
	private final Clock clock;
	private final JsonMapper json;
	/** Google's address for the keys leads on to another one. */
	private final HttpClient http = HttpClient.newBuilder().followRedirects(HttpClient.Redirect.NORMAL)
			.connectTimeout(Duration.ofSeconds(5)).build();
	private Map<Long, PublicKey> keys = Map.of();
	private Instant since = Instant.MIN;

	AdSignature(AdProperties ads, Clock clock, JsonMapper json) {
		this.ads = ads;
		this.clock = clock;
		this.json = json;
	}

	/** @param query everything after the question mark, exactly as it arrived */
	boolean fits(String query) {
		var parts = SIGNED.matcher(query == null ? "" : query);
		if (!parts.matches()) {
			return false;
		}
		var key = key(Long.parseLong(parts.group(3)));
		if (key == null) {
			return false;
		}
		try {
			var check = Signature.getInstance("SHA256withECDSA");
			check.initVerify(key);
			check.update(parts.group(1).getBytes(StandardCharsets.UTF_8));
			return check.verify(Base64.getUrlDecoder().decode(parts.group(2)));
		} catch (GeneralSecurityException | IllegalArgumentException e) {
			return false;
		}
	}

	private synchronized PublicKey key(long id) {
		var age = since == Instant.MIN ? KEEP : Duration.between(since, clock.instant());
		if (age.compareTo(KEEP) >= 0 || !keys.containsKey(id) && age.compareTo(ASK_AGAIN) >= 0) {
			keys = fetch();
			since = clock.instant();
		}
		return keys.get(id);
	}

	private Map<Long, PublicKey> fetch() {
		try {
			var answer = http.send(HttpRequest.newBuilder(ads.keys()).timeout(Duration.ofSeconds(5)).build(), BodyHandlers.ofString());
			if (answer.statusCode() != 200) {
				throw new IOException("status " + answer.statusCode());
			}
			var found = new HashMap<Long, PublicKey>();
			for (var key : json.readTree(answer.body()).path("keys")) {
				found.put(key.path("keyId").asLong(), KeyFactory.getInstance("EC")
						.generatePublic(new X509EncodedKeySpec(Base64.getDecoder().decode(key.path("base64").asString("")))));
			}
			return Map.copyOf(found);
		} catch (InterruptedException e) {
			Thread.currentThread().interrupt(); // the server stops
			throw later();
		} catch (IOException | JacksonException | GeneralSecurityException | IllegalArgumentException e) {
			log.warn("The keys for ads can't be read: {}", e.getClass().getSimpleName());
			throw later();
		}
	}

	/** Google tries a few more times. */
	private static ApiException later() {
		return new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "TRY_LATER", "The keys can't be read right now");
	}
}
