package app.moly;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.WebApplicationType;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.test.context.TestPropertySource;

/** The server as it is delivered: new moments, the shop and Hearts are off until someone decides otherwise. */
@ExtendWith(OutputCaptureExtension.class)
@TestPropertySource(properties = { "moly.new-moments=false", "moly.billing=off", "moly.hearts=false" })
class SwitchesTest extends ApiTest {

	@Test
	void switchedOffMeansRefusedButStillReadable() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		assertThat(mira.get("/v1/pair").body().get("statusKinds")).hasSize(5);
		mira.share(pairId, "IN_MEETING").refused(422, "INVALID_INPUT");
		mira.share(pairId, "BUSY").ok();
		db.sql("update current_status set kind = 'IN_MEETING'").update(); // shared before it was switched off
		assertThat(kai.get("/v1/pair").ok().body().at("/partner/status/kind").asString()).isEqualTo("IN_MEETING");

		mira.post("/v1/purchases", Map.of("store", "SANDBOX", "receipt", "lifetime:12345678")).refused(409, "BILLING_OFF");
		post("/v1/purchases/news", null, Map.of("event", Map.of())).refused(404, "NOT_FOUND");
		var plan = mira.get("/v1/plan").ok().body();
		assertThat(plan.get("billing").asString()).isEqualTo("OFF");
		assertThat(plan.get("prices")).isEmpty();
		assertThat(plan.get("level").asString()).isEqualTo("free");
	}

	@Test
	void withoutHeartsNothingIsCountedOrKept() {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		mira.get("/v1/hearts").refused(404, "NOT_FOUND");
		mira.get("/v1/hearts/history").refused(404, "NOT_FOUND");
		mira.post("/v1/hearts/check-in", Map.of("zone", "Asia/Kolkata")).refused(404, "NOT_FOUND");
		mira.post("/v1/hearts/unlock", Map.of("item", "bunny", "price", 200)).refused(404, "NOT_FOUND");
		mira.post("/v1/hearts/collect", Map.of("achievement", "hello")).refused(404, "NOT_FOUND");
		mira.post("/v1/hearts/ads", null).refused(404, "NOT_FOUND");
		get("/v1/ads/verified", null).refused(404, "NOT_FOUND");
		mira.share(pairId, "AWAKE").ok();
		mira.send(pairId, "HUG").ok();
		assertThat(db.sql("select count(*) from wallets").query(Integer.class).single()).isZero();
	}

	@Test
	void whatSomeoneUnlockedStaysTheirsWhileHeartsAreOff() {
		var mira = person("mira");
		mira.saveCharacter("mira", Map.of("avatar", "cocoa")).refused(403, "NOT_UNLOCKED");
		db.sql("""
				insert into heart_entries (user_id, amount, reason, about, created_at) select id, -150, 'UNLOCK', 'cocoa', now() from users""").update();
		mira.saveCharacter("mira", Map.of("avatar", "cocoa")).ok();
	}

	@Test
	void productionRefusesTheTestShop() {
		var app = new SpringApplicationBuilder(MolyApplication.class).web(WebApplicationType.NONE).profiles("prod");
		assertThatThrownBy(() -> app.run("--moly.billing=sandbox", "--moly.secret=" + "s".repeat(40), "--spring.flyway.enabled=false",
				"--spring.datasource.password=none", "--logging.level.root=OFF")).rootCause().hasMessageContaining("MOLY_BILLING");
	}

	@Test
	void theRealShopNeedsBothItsKeysAndNeverCountsTestPurchasesInProduction(CapturedOutput output) {
		var key = "--moly.revenuecat.key=very-private";
		var hook = "--moly.revenuecat.hook=" + "h".repeat(32);
		for (var half : List.of(List.of(key), List.of(hook), List.of(key, "--moly.revenuecat.hook=too-short"))) {
			assertThatThrownBy(() -> sellInProduction(half)).rootCause().hasMessageContaining("MOLY_REVENUECAT_HOOK");
		}
		assertThatThrownBy(() -> sellInProduction(List.of(key, hook, "--moly.revenuecat.testing=true"))).rootCause()
				.hasMessageContaining("testing");
		assertThat(output).doesNotContain("very-private");
	}

	private static void sellInProduction(List<String> settings) {
		var all = new ArrayList<>(List.of("--moly.billing=revenuecat", "--moly.secret=" + "s".repeat(40), "--spring.flyway.enabled=false",
				"--spring.datasource.password=none"));
		all.addAll(settings);
		new SpringApplicationBuilder(MolyApplication.class).web(WebApplicationType.NONE).profiles("prod").run(all.toArray(String[]::new));
	}

	/** The update then goes back to the version before, instead of running without pushes unnoticed. */
	@Test
	void halfASettingForPushesIsNoticedAndTheKeyIsNotShown(CapturedOutput output) {
		var app = new SpringApplicationBuilder(MolyApplication.class).web(WebApplicationType.NONE);
		assertThatThrownBy(() -> app.run("--moly.apns.key=very-private", "--moly.apns.key-id=KEY4567890", "--moly.secret=" + "s".repeat(40),
				"--spring.flyway.enabled=false", "--spring.datasource.password=none")).rootCause().hasMessageContaining("MOLY_APNS_TEAM_ID");
		assertThat(output).contains("MOLY_APNS_TEAM_ID").doesNotContain("very-private");
	}
}
