package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import com.sun.net.httpserver.HttpServer;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springframework.http.MediaType;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

/** Real purchases: RevenueCat knows them, and our server asks it each time. Here it is a small server of our own. */
class RevenueCatTest extends ApiTest {

	private static final String HOOK = "a-secret-that-only-revenuecat-knows";
	private static final Map<String, Customer> customers = new ConcurrentHashMap<>();
	private static final List<String> calls = new CopyOnWriteArrayList<>();
	private static HttpServer server;
	private static volatile int broken;

	@Autowired
	ApplicationContext context;

	private Person mira;
	private Person kai;

	@DynamicPropertySource
	static void shop(DynamicPropertyRegistry properties) throws Exception {
		server = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
		server.createContext("/v1/subscribers/", exchange -> {
			var id = exchange.getRequestURI().getPath().substring("/v1/subscribers/".length());
			var known = "Bearer sk_ours".equals(exchange.getRequestHeaders().getFirst("Authorization"));
			calls.add(exchange.getRequestMethod() + " " + id);
			var status = !known ? 401 : broken != 0 ? broken : exchange.getRequestMethod().equals("DELETE") && !customers.containsKey(id) ? 404
					: customers.containsKey(id) ? 200 : 201;
			if (status == 200 && exchange.getRequestMethod().equals("DELETE")) {
				customers.remove(id);
			}
			var body = customers.getOrDefault(id, new Customer()).json().getBytes(StandardCharsets.UTF_8);
			exchange.sendResponseHeaders(status, body.length);
			exchange.getResponseBody().write(body);
			exchange.close();
		});
		server.start();
		properties.add("moly.billing", () -> "revenuecat");
		properties.add("moly.revenuecat.key", () -> "sk_ours");
		properties.add("moly.revenuecat.hook", () -> HOOK);
		properties.add("moly.revenuecat.host", () -> "http://localhost:" + server.getAddress().getPort());
	}

	@AfterAll
	static void close() {
		server.stop(0);
	}

	/** Somebody at RevenueCat, in the words of its interface (version 1). */
	private static class Customer {

		final Map<String, Map<String, String>> subscriptions = new LinkedHashMap<>();
		final List<String> once = new ArrayList<>();
		final List<String> unlocked = new ArrayList<>();
		String store = "app_store";

		Customer has(String product, Instant until) {
			subscriptions.put(product, new LinkedHashMap<>(Map.of("expires_date", until.toString())));
			return this;
		}

		Customer but(String product, String field, Instant at) {
			subscriptions.get(product).put(field, at.toString());
			return this;
		}

		Customer paidOnce(String product, String entitlement) {
			once.add(product);
			unlocked.add(entitlement);
			return this;
		}

		String json() {
			var now = TestClock.NOW.get();
			var subs = subscriptions.entrySet().stream().map(s -> {
				var fields = new StringBuilder();
				for (var name : List.of("billing_issues_detected_at", "expires_date", "grace_period_expires_date", "refunded_at",
						"unsubscribe_detected_at")) {
					var value = s.getValue().get(name);
					fields.append("\"").append(name).append("\":").append(value == null ? "null" : "\"" + value + "\"").append(",");
				}
				return "\"%s\":{%s\"is_sandbox\":true,\"ownership_type\":\"PURCHASED\",\"period_type\":\"normal\",\"store\":\"%s\"}"
						.formatted(s.getKey(), fields, store);
			}).toList();
			var paid = once.stream().map(p -> "\"%s\":[{\"id\":\"1\",\"is_sandbox\":true,\"purchase_date\":\"%s\",\"store\":\"%s\"}]"
					.formatted(p, now, store)).toList();
			var open = unlocked.stream().map(e -> "\"%s\":{\"expires_date\":null,\"product_identifier\":\"x\"}".formatted(e)).toList();
			return """
					{"request_date":"%s","request_date_ms":%d,"subscriber":{"entitlements":{%s},"non_subscriptions":{%s},"subscriptions":{%s}}}"""
					.formatted(now, now.toEpochMilli(), String.join(",", open), String.join(",", paid), String.join(",", subs));
		}
	}

	@BeforeEach
	void people() {
		customers.clear();
		broken = 0;
		mira = person("mira");
		kai = person("kai");
		calls.clear();
	}

	private String id(Person person) {
		return person.get("/v1/me").ok().body().get("id").asString();
	}

	private Customer customer(Person person) {
		return customers.computeIfAbsent(id(person), id -> new Customer());
	}

	private Reply show(Person person) {
		return person.post("/v1/purchases", Map.of("store", "REVENUECAT", "receipt", "anything"));
	}

	private String plan(Person person) {
		var plan = person.get("/v1/plan").ok().body();
		return plan.get("plan").asString() + " " + plan.get("source").asString() + " " + plan.get("state").asString();
	}

	private int news(String secret, Map<String, Object> event) throws Exception {
		var request = MockMvcRequestBuilders.post("/v1/purchases/news").contentType(MediaType.APPLICATION_JSON)
				.content(json.writeValueAsString(Map.of("api_version", "1.0", "event", event)));
		if (secret != null) {
			request.header("Authorization", secret);
		}
		return mvc.perform(request).andReturn().getResponse().getStatus();
	}

	private void look() {
		ReflectionTestUtils.invokeMethod(context.getBean("purchases"), "look");
	}

	private static Instant in(Duration time) {
		return TestClock.NOW.get().plus(time);
	}

	@Test
	void whatSomebodyBoughtCoversBoth() {
		var pairId = pair(mira, kai);
		assertThat(mira.get("/v1/plan").ok().body().get("billing").asString()).isEqualTo("REVENUECAT");
		assertThat(mira.get("/v1/plan").ok().body().get("prices")).as("the phone has them from its store").isEmpty();
		assertThat(show(mira).ok().body().get("state").asString()).as("nothing bought").isEqualTo("NONE");

		customer(mira).has("plus_monthly", in(Duration.ofDays(30)));
		var before = kai.get("/v1/pair").ok().body().get("revision").asLong();
		var plan = show(mira).ok().body();
		assertThat(Instant.parse(plan.get("expiresAt").asString())).as("an hour more, for the renewal").isEqualTo(in(Duration.ofDays(30).plusHours(1)));
		assertThat(plan(mira)).isEqualTo("plus OWN ACTIVE");
		assertThat(plan(kai)).isEqualTo("plus PARTNER ACTIVE");
		assertThat(kai.get("/v1/pair").body().get("revision").asLong()).as("the partner hears of it").isGreaterThan(before);

		customer(mira).has("pro_yearly:yearly", in(Duration.ofDays(365))); // as Google names it
		show(mira).ok();
		assertThat(plan(kai)).isEqualTo("pro PARTNER ACTIVE");
		kai.delete("/v1/pair?pairId=" + pairId).ok();
		assertThat(plan(kai)).isEqualTo("free NONE NONE");
	}

	@Test
	void everythingThatCanHappenToASubscription() {
		var month = Duration.ofDays(30);
		var c = customer(mira).has("pro_monthly", in(month));
		show(mira).ok();
		c.but("pro_monthly", "unsubscribe_detected_at", in(Duration.ZERO));
		pass(Duration.ofMinutes(1));
		show(mira).ok();
		assertThat(plan(mira)).isEqualTo("pro OWN CANCELED");
		c.has("pro_monthly", in(month)).but("pro_monthly", "billing_issues_detected_at", in(Duration.ZERO));
		pass(Duration.ofMinutes(1));
		show(mira).ok();
		assertThat(plan(mira)).isEqualTo("pro OWN GRACE");
		c.has("pro_monthly", in(Duration.ofMinutes(-5))).but("pro_monthly", "billing_issues_detected_at", in(Duration.ofHours(-1)))
				.but("pro_monthly", "grace_period_expires_date", in(Duration.ofDays(6)));
		pass(Duration.ofMinutes(1));
		show(mira).ok();
		assertThat(plan(mira)).as("the store still tries").isEqualTo("pro OWN GRACE");
		c.has("pro_monthly", in(Duration.ofMinutes(-5)));
		pass(Duration.ofMinutes(1));
		show(mira).ok();
		assertThat(plan(mira)).isEqualTo("free NONE EXPIRED");
		c.has("pro_monthly", in(month)).but("pro_monthly", "refunded_at", in(Duration.ZERO));
		pass(Duration.ofMinutes(1));
		show(mira).ok();
		assertThat(plan(mira)).isEqualTo("free NONE REFUNDED");
	}

	@Test
	void onceIsForGoodUnlessItIsPaidBack() {
		customer(mira).paidOnce("lifetime", "lifetime");
		assertThat(show(mira).ok().body().get("expiresAt").isNull()).isTrue();
		assertThat(plan(mira)).isEqualTo("lifetime OWN ACTIVE");
		pass(Duration.ofDays(29));
		assertThat(plan(mira.refreshed())).isEqualTo("lifetime OWN ACTIVE");
		customer(mira).unlocked.clear();
		look();
		assertThat(plan(mira)).as("found out by itself").isEqualTo("free NONE REFUNDED");
	}

	@Test
	void newsIsOnlyAReasonToAsk() throws Exception {
		pair(mira, kai);
		customer(mira).has("plus_monthly", in(Duration.ofDays(30)));
		Map<String, Object> event = Map.of("type", "INITIAL_PURCHASE", "app_user_id", id(mira), "product_id", "pro_yearly");
		assertThat(news(null, event)).isEqualTo(403);
		assertThat(news("Bearer " + HOOK + "x", event)).isEqualTo(403);
		assertThat(calls).isEmpty();
		assertThat(news(HOOK, event)).isEqualTo(200);
		assertThat(plan(kai)).as("what RevenueCat answers, not what the message said").isEqualTo("plus PARTNER ACTIVE");

		calls.clear();
		assertThat(news(HOOK, Map.of("type", "TEST", "app_user_id", "$RCAnonymousID:1", "original_app_user_id", UUID.randomUUID().toString()))).isEqualTo(200);
		assertThat(news(HOOK, Map.of("type", "TEST"))).isEqualTo(200);
		assertThat(calls).as("nobody we know").isEmpty();

		broken = 500;
		assertThat(news(HOOK, event)).as("so that it comes again").isEqualTo(503);
		assertThat(plan(mira)).isEqualTo("plus OWN ACTIVE");
	}

	@Test
	void aPurchaseGoesAlongToANewAccount() throws Exception {
		var subscription = customer(mira).has("pro_monthly", in(Duration.ofDays(30)));
		show(mira).ok();
		pass(Duration.ofMinutes(1));
		customers.put(id(kai), subscription);
		customers.put(id(mira), new Customer());
		show(kai).ok();
		assertThat(plan(kai)).isEqualTo("pro OWN ACTIVE");
		assertThat(news(HOOK, Map.of("type", "TRANSFER", "transferred_from", List.of(id(mira)), "transferred_to", List.of(id(kai))))).isEqualTo(200);
		assertThat(plan(mira)).isEqualTo("free NONE REVOKED");
		assertThat(plan(kai)).isEqualTo("pro OWN ACTIVE");
	}

	@Test
	void aRenewalIsFoundEvenWhenTheNewsGotLost() {
		pair(mira, kai);
		var c = customer(mira).has("plus_monthly", in(Duration.ofDays(20)));
		show(mira).ok();
		calls.clear();
		look();
		assertThat(calls).as("nothing to ask yet").isEmpty();
		pass(Duration.ofDays(20));
		c.has("plus_monthly", in(Duration.ofDays(30)));
		assertThat(plan(mira.refreshed())).as("nobody has said yet that it ended").isEqualTo("plus OWN ACTIVE");
		look();
		assertThat(calls).hasSize(1);
		pass(Duration.ofHours(2));
		assertThat(plan(kai.refreshed())).isEqualTo("plus PARTNER ACTIVE");

		pass(Duration.ofDays(25));
		c.subscriptions.clear();
		broken = 502;
		look();
		assertThat(plan(mira.refreshed())).as("a shop that can't be asked takes nothing away").isEqualTo("plus OWN ACTIVE");
		broken = 0;
		look();
		assertThat(plan(mira)).isEqualTo("free NONE REVOKED");
	}

	@Test
	void whatIsNotRenewedEndsAsSoonAsThatIsKnownAndAfterAnHourAtTheLatest() {
		var c = customer(mira).has("plus_monthly", in(Duration.ofDays(20)));
		customer(kai).has("plus_monthly", in(Duration.ofDays(20))).but("plus_monthly", "unsubscribe_detected_at", in(Duration.ZERO));
		show(mira).ok();
		show(kai).ok();
		pass(Duration.ofDays(20));
		assertThat(plan(kai.refreshed())).as("called off, so there is nothing to wait for").isEqualTo("free NONE EXPIRED");
		broken = 500;
		look();
		assertThat(plan(mira.refreshed())).isEqualTo("plus OWN ACTIVE");
		pass(Duration.ofHours(1));
		assertThat(plan(mira.refreshed())).isEqualTo("free NONE EXPIRED");
		c.has("plus_monthly", in(Duration.ofDays(30)));
		broken = 0;
		look();
		assertThat(plan(mira)).as("paid after all").isEqualTo("plus OWN ACTIVE");
		c.has("plus_monthly", in(Duration.ofMinutes(1)));
		show(mira).ok();
		pass(Duration.ofMinutes(2));
		look();
		assertThat(plan(mira)).isEqualTo("free NONE EXPIRED");
	}

	@Test
	void purchasesInTheTestStoreAndUnknownOnesUnlockNothing() {
		var c = customer(mira).has("pro_monthly", in(Duration.ofDays(30))).paidOnce("lifetime", "lifetime");
		c.store = "test_store";
		show(mira).ok();
		assertThat(plan(mira)).isEqualTo("free NONE NONE");
		c.store = "play_store";
		c.subscriptions.clear();
		c.once.clear();
		c.has("gold_monthly", in(Duration.ofDays(30)));
		show(mira).ok();
		assertThat(plan(mira)).isEqualTo("free NONE NONE");
	}

	@Test
	void whileTheShopCannotBeAskedNothingChanges() {
		customer(mira).has("plus_monthly", in(Duration.ofDays(30)));
		for (var status : new int[] { 401, 429, 500 }) {
			broken = status;
			show(mira).refused(503, "SHOP_UNREACHABLE");
		}
		broken = 0;
		show(mira).ok();
		broken = 500;
		show(mira).refused(503, "SHOP_UNREACHABLE");
		assertThat(plan(mira)).isEqualTo("plus OWN ACTIVE");
		mira.post("/v1/purchases", Map.of("store", "SANDBOX", "receipt", "lifetime:12345678")).refused(409, "BILLING_OFF");
	}

	@Test
	void whoLeavesIsForgottenThereToo() {
		customer(mira).has("plus_monthly", in(Duration.ofDays(30)));
		show(mira).ok();
		var gone = id(mira);
		db.sql("update users set erase_after = now() - interval '1 day' where id = ?::uuid").param(gone).update();
		ReflectionTestUtils.invokeMethod(context.getBean("housekeeping"), "purge");
		broken = 500;
		look();
		assertThat(customers).containsKey(gone);
		broken = 0;
		look();
		assertThat(customers).doesNotContainKey(gone);
		calls.clear();
		look();
		assertThat(calls).as("told once").isEmpty();
	}
}
