package app.moly.billing;

import app.moly.common.ApiException;
import java.io.IOException;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;
import java.time.Clock;
import java.time.DateTimeException;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Map;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * The App Store and Google Play, through RevenueCat: it checks receipts with both and hears of renewals, refunds and
 * cancellations. It knows people by the random id of their account and nothing else from us.
 * https://www.revenuecat.com/docs/api-v1
 *
 * <p>Purchases in Apple's sandbox count: that is how Apple's reviewers and people with TestFlight buy, and nobody else can.
 */
@Component
@ConditionalOnProperty(name = "moly.billing", havingValue = "revenuecat")
class RevenueCat implements Shop {

	static final String NAME = "REVENUECAT";

	private static final Logger log = LoggerFactory.getLogger(RevenueCat.class);

	private final RevenueCatProperties settings;
	private final Catalog catalog;
	private final Clock clock;
	private final JsonMapper json;
	private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();

	RevenueCat(RevenueCatProperties settings, Catalog catalog, Clock clock, JsonMapper json, Environment environment) {
		if (settings.testing() && environment.acceptsProfiles(Profiles.of("prod"))) {
			throw new IllegalStateException("moly.revenuecat.testing gives paid plans away and is not allowed in production");
		}
		if (settings.key().isEmpty() || settings.hook().length() < 32) {
			throw new IllegalStateException("MOLY_BILLING=revenuecat needs MOLY_REVENUECAT_KEY, and 32 characters or more in MOLY_REVENUECAT_HOOK");
		}
		this.settings = settings;
		this.catalog = catalog;
		this.clock = clock;
		this.json = json;
	}

	@Override
	public String name() {
		return NAME;
	}

	@Override
	public Map<String, String> prices() {
		return Map.of();
	}

	@Override
	public boolean knowsBuyers() {
		return true;
	}

	/** The receipt went from the phone to RevenueCat, so only the buyer matters here. */
	@Override
	public Answer ask(UUID buyer, String receipt) {
		var answer = call("GET", buyer);
		if (answer.statusCode() != 200 && answer.statusCode() != 201) { // 201 for somebody it hasn't heard of
			throw later(answer.statusCode() + "");
		}
		try {
			var body = json.readTree(answer.body());
			var toldAt = Instant.ofEpochMilli(body.path("request_date_ms").asLong());
			var found = new ArrayList<Confirmed>();
			for (var bought : body.path("subscriber").path("subscriptions").properties()) {
				var id = id(bought.getKey());
				if (counts(id, bought.getValue())) {
					found.add(subscription(buyer, id, bought.getValue(), toldAt));
				}
			}
			for (var bought : body.path("subscriber").path("non_subscriptions").properties()) {
				var id = id(bought.getKey());
				if (bought.getValue().valueStream().anyMatch(one -> counts(id, one))) {
					var still = unlocked(body.path("subscriber").path("entitlements").path(catalog.offers().get(id).plan()), toldAt);
					found.add(new Confirmed(reference(buyer, id), id, still ? State.ACTIVE : State.REFUNDED, null));
				}
			}
			return new Answer(found, true, toldAt);
		} catch (JacksonException | DateTimeException e) {
			throw later(e.getClass().getSimpleName());
		}
	}

	@Override
	public boolean forget(UUID buyer) {
		var status = call("DELETE", buyer).statusCode();
		if (status != 200 && status != 404) {
			log.warn("RevenueCat didn't erase somebody: {}", status);
		}
		return status == 200 || status == 404;
	}

	private Confirmed subscription(UUID buyer, String id, JsonNode s, Instant now) {
		var ends = time(s, "expires_date");
		var grace = time(s, "grace_period_expires_date");
		if (grace != null && (ends == null || grace.isAfter(ends))) {
			ends = grace;
		}
		State state;
		if (time(s, "refunded_at") != null) {
			state = State.REFUNDED;
		} else if (ends != null && !ends.isAfter(now)) {
			state = State.EXPIRED;
		} else if (time(s, "billing_issues_detected_at") != null) {
			state = State.GRACE;
		} else {
			state = time(s, "unsubscribe_detected_at") != null ? State.CANCELED : State.ACTIVE;
		}
		return new Confirmed(reference(buyer, id), id, state, ends);
	}

	/** Something that is paid once has no end and no word about a refund. Only what it unlocks goes away. */
	private static boolean unlocked(JsonNode entitlement, Instant now) {
		if (!entitlement.isObject()) {
			return false;
		}
		var ends = time(entitlement, "expires_date");
		return ends == null || ends.isAfter(now);
	}

	private boolean counts(String id, JsonNode purchase) {
		return catalog.offers().containsKey(id) && (settings.testing() || !purchase.path("store").asString("").equals("test_store"));
	}

	/** Google adds the kind of payment to the name of a product. */
	private static String id(String product) {
		return product.split(":")[0];
	}

	/** RevenueCat knows one purchase of each kind for a person, and moves it along when they change their account. */
	private static String reference(UUID buyer, String id) {
		return buyer + ":" + id;
	}

	private static Instant time(JsonNode node, String name) {
		var text = node.path(name).asString("");
		return text.isEmpty() ? null : Instant.parse(text);
	}

	private HttpResponse<String> call(String method, UUID buyer) {
		try {
			return http.send(HttpRequest.newBuilder(settings.host().resolve("/v1/subscribers/" + buyer)).timeout(Duration.ofSeconds(8))
					.header("authorization", "Bearer " + settings.key()).method(method, HttpRequest.BodyPublishers.noBody()).build(),
					BodyHandlers.ofString());
		} catch (InterruptedException e) {
			Thread.currentThread().interrupt(); // the server stops
			throw later("stopping");
		} catch (IOException e) {
			throw later(e.getClass().getSimpleName());
		}
	}

	private static ApiException later(String why) {
		log.warn("RevenueCat can't be asked: {}", why); // never who
		return new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "SHOP_UNREACHABLE", "The purchase can't be checked right now");
	}
}
