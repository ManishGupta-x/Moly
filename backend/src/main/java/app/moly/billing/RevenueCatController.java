package app.moly.billing;

import app.moly.common.ApiException;
import io.swagger.v3.oas.annotations.Hidden;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RestController;
import tools.jackson.databind.JsonNode;

/**
 * RevenueCat calls this when something has happened to a purchase. Its words are only a reason to ask: who it is about
 * counts, and everything else comes from {@link RevenueCat#ask}. Any other answer than 200 makes it call again.
 */
@Hidden
@RestController
class RevenueCatController {

	private final RevenueCatProperties settings;
	private final List<Shop> shops;
	private final Purchases purchases;

	RevenueCatController(RevenueCatProperties settings, List<Shop> shops, Purchases purchases) {
		this.settings = settings;
		this.shops = shops;
		this.purchases = purchases;
	}

	@PostMapping("/v1/purchases/news")
	void news(@RequestHeader(name = HttpHeaders.AUTHORIZATION, defaultValue = "") String hook, @RequestBody JsonNode body) {
		if (shops.stream().noneMatch(shop -> shop.name().equals(RevenueCat.NAME))) {
			throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "This shop is not open");
		}
		if (!MessageDigest.isEqual(hook.getBytes(StandardCharsets.UTF_8), settings.hook().getBytes(StandardCharsets.UTF_8))) {
			throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Not allowed");
		}
		var event = body.path("event");
		var buyers = new LinkedHashSet<UUID>();
		for (var name : List.of("app_user_id", "original_app_user_id")) {
			add(buyers, event.path(name));
		}
		for (var name : List.of("aliases", "transferred_from", "transferred_to")) { // when a purchase goes to another account
			event.path(name).forEach(id -> add(buyers, id));
		}
		purchases.news(buyers, RevenueCat.NAME);
	}

	private static void add(LinkedHashSet<UUID> buyers, JsonNode id) {
		try {
			buyers.add(UUID.fromString(id.asString("")));
		} catch (IllegalArgumentException e) {
			// one of its own ids, for somebody who isn't signed in
		}
	}
}
