package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/** What a purchase unlocks, for whom, and when that ends. */
class PlanTest extends ApiTest {

	private static String id() {
		return UUID.randomUUID().toString();
	}

	private Reply buy(Person person, String receipt) {
		return person.post("/v1/purchases", Map.of("store", "SANDBOX", "receipt", receipt));
	}

	private void sees(Person person, String level, String source, String state) {
		var plan = person.get("/v1/plan").ok().body();
		assertThat(plan.get("level").asString() + " " + plan.get("source").asString() + " " + plan.get("state").asString())
				.isEqualTo(level + " " + source + " " + state);
	}

	@Test
	void onePurchaseCoversTheCoupleAndOnlyWhilePaired() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		sees(mira, "free", "NONE", "NONE");
		buy(mira, "plus_monthly:" + id()).ok();
		sees(mira, "plus", "OWN", "ACTIVE");
		sees(kai, "plus", "PARTNER", "ACTIVE");
		var borrowed = kai.get("/v1/plan").body();
		assertThat(borrowed.get("offer").isNull()).as("the partner learns nothing about the purchase").isTrue();
		assertThat(java.time.Instant.parse(borrowed.get("expiresAt").asString()))
				.isEqualTo(TestClock.NOW.get().plus(Duration.ofDays(3)));

		kai.delete("/v1/pair?pairId=" + pairId).ok();
		sees(mira, "plus", "OWN", "ACTIVE");
		sees(kai, "free", "NONE", "NONE");
		var noor = person("noor");
		pair(mira, noor);
		sees(noor, "plus", "PARTNER", "ACTIVE");
		sees(kai, "free", "NONE", "NONE");
	}

	@Test
	void theHighestPlanOfTheTwoCounts() {
		var mira = person("mira");
		var kai = person("kai");
		pair(mira, kai);
		buy(mira, "plus_yearly:" + id()).ok();
		buy(kai, "pro_monthly:" + id()).ok();
		sees(mira, "pro", "PARTNER", "ACTIVE");
		sees(kai, "pro", "OWN", "ACTIVE");
		pass(Duration.ofDays(31));
		sees(mira.refreshed(), "plus", "OWN", "ACTIVE");
		sees(kai.refreshed(), "plus", "PARTNER", "ACTIVE");
	}

	@Test
	void aLifetimePurchaseNeverEndsAndCanBeRestored() {
		var mira = person("mira");
		var receipt = "lifetime:" + id();
		var plan = buy(mira, receipt).ok().body();
		assertThat(plan.get("plan").asString()).isEqualTo("lifetime");
		assertThat(plan.get("level").asString()).isEqualTo("pro");
		assertThat(plan.get("expiresAt").isNull()).isTrue();
		buy(mira, receipt).ok();
		assertThat(db.sql("select count(*) from purchases").query(Integer.class).single()).isEqualTo(1);
		pass(Duration.ofDays(29));
		sees(mira.refreshed(), "pro", "OWN", "ACTIVE");
	}

	@Test
	void everyStateOfAPurchase() {
		var mira = person("mira");
		var id = id();
		var now = TestClock.NOW.get().getEpochSecond();
		buy(mira, "pro_yearly:" + id + ":PENDING:" + now).ok();
		sees(mira, "free", "NONE", "PENDING");
		buy(mira, "pro_yearly:" + id + ":ACTIVE:" + (now + 1)).ok();
		sees(mira, "pro", "OWN", "ACTIVE");
		buy(mira, "pro_yearly:" + id + ":GRACE:" + (now + 2)).ok();
		sees(mira, "pro", "OWN", "GRACE");
		buy(mira, "pro_yearly:" + id + ":CANCELED:" + (now + 3)).ok();
		sees(mira, "pro", "OWN", "CANCELED");
		buy(mira, "pro_yearly:" + id + ":REFUNDED:" + (now + 5)).ok();
		sees(mira, "free", "NONE", "REFUNDED");
		buy(mira, "pro_yearly:" + id + ":ACTIVE:" + (now + 4)).ok();
		sees(mira, "free", "NONE", "REFUNDED"); // late news changes nothing
		buy(mira, "pro_yearly:" + id + ":ACTIVE:" + (now + 5)).ok();
		buy(mira, "pro_yearly:" + id + ":REVOKED:" + (now + 6)).ok();
		sees(mira, "free", "NONE", "REVOKED");
	}

	@Test
	void aReceiptBelongsToOneAccountAndNonsenseUnlocksNothing() {
		var mira = person("mira");
		var kai = person("kai");
		var receipt = "pro_monthly:" + id();
		buy(mira, receipt).ok();
		buy(kai, receipt).refused(422, "PURCHASE_REFUSED");
		buy(kai, receipt + ":REFUNDED").refused(422, "PURCHASE_REFUSED");
		sees(mira, "pro", "OWN", "ACTIVE");
		buy(kai, "gold_monthly:" + id()).refused(422, "PURCHASE_REFUSED");
		buy(kai, "plus_monthly").refused(422, "PURCHASE_REFUSED");
		kai.post("/v1/purchases", Map.of("store", "GOOGLE", "receipt", receipt)).refused(409, "BILLING_OFF");
		sees(kai, "free", "NONE", "NONE");
		post("/v1/purchases", null, Map.of("store", "SANDBOX", "receipt", receipt)).refused(401, "SESSION_EXPIRED");
	}

	@Test
	void anOutfitNeedsItsPlanAndComesOffWhenThatEnds() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		var picnic = Map.of("base", "kit", "skin", "honey", "outfitColor", "picnic");
		mira.saveCharacter("mira", picnic).refused(403, "PLAN_REQUIRED");
		buy(kai, "plus_monthly:" + id()).ok();
		mira.saveCharacter("mira", picnic).ok();
		mira.saveCharacter("mira", Map.of("outfitColor", "winter")).refused(403, "PLAN_REQUIRED");
		assertThat(kai.get("/v1/pair").body().at("/partner/look/outfitColor").asString()).isEqualTo("picnic");
		pass(Duration.ofDays(29));
		mira.refreshed();
		kai.refreshed();
		assertThat(kai.get("/v1/pair").body().at("/partner/look/outfitColor").asString()).isEqualTo("picnic");
		pass(Duration.ofDays(1));
		assertThat(kai.refreshed().get("/v1/pair").body().at("/partner/look/outfitColor").asString()).isEqualTo("charcoal");
		assertThat(mira.refreshed().get("/v1/me").body().at("/look/outfitColor").asString()).as("kept").isEqualTo("picnic");
		mira.saveCharacter("mira", Map.of("base", "bun", "outfitColor", "picnic")).ok(); // may change around it
		mira.saveCharacter("mira", Map.of("outfitColor", "rose")).refused(403, "PLAN_REQUIRED");
		mira.share(pairId, "AWAKE").ok(); // nothing that connects them depends on a plan
	}
}
