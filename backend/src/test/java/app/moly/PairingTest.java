package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.Test;

class PairingTest extends ApiTest {

	private static final Map<String, Object> YES = Map.of("consent", true);

	@Test
	void nothingIsSharedUntilBothConfirm() {
		var mira = person("mira");
		var kai = person("kai");
		var invite = mira.post("/v1/invites", null).ok().body();
		var id = invite.get("inviteId").asString();
		assertThat(mira.get("/v1/invites/" + id).ok().body().get("state").asString()).isEqualTo("WAITING");

		var claimed = kai.post("/v1/invites/claim", Map.of("code", invite.get("code").asString())).ok().body();
		assertThat(claimed.get("state").asString()).isEqualTo("CONFIRMING");
		assertThat(claimed.at("/partner/nickname").asString()).isEqualTo("mira");

		var half = kai.post("/v1/invites/" + id + "/confirm", YES).ok().body();
		assertThat(half.get("state").asString()).isEqualTo("CONFIRMING");
		assertThat(half.get("youConfirmed").asBoolean()).isTrue();
		kai.get("/v1/pair").refused(404, "NOT_PAIRED");

		assertThat(mira.post("/v1/invites/" + id + "/confirm", YES).ok().body().get("state").asString()).isEqualTo("PAIRED");
		assertThat(kai.get("/v1/pair").ok().body().at("/partner/nickname").asString()).isEqualTo("mira");
		assertThat(mira.get("/v1/pair").ok().body().at("/partner/nickname").asString()).isEqualTo("kai");
		assertThat(mira.post("/v1/invites/" + id + "/confirm", YES).ok().body().get("state").asString()).isEqualTo("PAIRED");
	}

	@Test
	void consentMustBeExplicit() {
		var mira = person("mira");
		var kai = person("kai");
		var invite = mira.post("/v1/invites", null).ok().body();
		kai.post("/v1/invites/claim", Map.of("code", invite.get("code").asString())).ok();
		var confirm = "/v1/invites/" + invite.get("inviteId").asString() + "/confirm";
		kai.post(confirm, Map.of()).refused(422, "INVALID_INPUT");
		kai.post(confirm, Map.of("consent", false)).refused(422, "INVALID_INPUT");
	}

	@Test
	void ownUsedUnknownAndExpiredCodesAreRefused() {
		var mira = person("mira");
		var kai = person("kai");
		var third = person("third");
		var code = Map.of("code", mira.post("/v1/invites", null).ok().body().get("code").asString());
		mira.post("/v1/invites/claim", code).refused(409, "OWN_INVITE");
		kai.post("/v1/invites/claim", code).ok();
		third.post("/v1/invites/claim", code).refused(410, "INVITE_CLOSED");
		third.post("/v1/invites/claim", Map.of("code", "ZZZZZZZZ")).refused(410, "INVITE_CLOSED");

		var later = Map.of("code", third.post("/v1/invites", null).ok().body().get("code").asString());
		pass(Duration.ofMinutes(15));
		var fresh = person("fresh");
		fresh.post("/v1/invites/claim", later).refused(410, "INVITE_CLOSED");
	}

	@Test
	void codesAreForgivingToType() {
		var mira = person("mira");
		var kai = person("kai");
		var code = mira.post("/v1/invites", null).ok().body().get("code").asString();
		kai.post("/v1/invites/claim", Map.of("code", " " + code.substring(0, 4).toLowerCase() + "-" + code.substring(4))).ok();
	}

	@Test
	void decliningClosesTheInviteForBoth() {
		var mira = person("mira");
		var kai = person("kai");
		var invite = mira.post("/v1/invites", null).ok().body();
		var path = "/v1/invites/" + invite.get("inviteId").asString();
		kai.post("/v1/invites/claim", Map.of("code", invite.get("code").asString())).ok();
		kai.delete(path).ok();
		var view = mira.get(path).ok().body();
		assertThat(view.get("state").asString()).isEqualTo("CLOSED");
		assertThat(view.get("partner").isNull()).isTrue();
		mira.post(path + "/confirm", YES).refused(410, "INVITE_CLOSED");
	}

	@Test
	void guessingCodesIsRateLimited() {
		var mira = person("mira");
		for (int i = 0; i < 10; i++) {
			mira.post("/v1/invites/claim", Map.of("code", "ZZZZZZZ" + i)).refused(410, "INVITE_CLOSED");
		}
		mira.post("/v1/invites/claim", Map.of("code", "ZZZZZZZZ")).refused(429, "TOO_MANY_REQUESTS");
	}

	@Test
	void strangersCannotSeeConfirmOrCancelAnInvite() {
		var mira = person("mira");
		var kai = person("kai");
		var stranger = person("stranger");
		var invite = mira.post("/v1/invites", null).ok().body();
		var path = "/v1/invites/" + invite.get("inviteId").asString();
		kai.post("/v1/invites/claim", Map.of("code", invite.get("code").asString())).ok();
		stranger.get(path).refused(404, "NOT_FOUND");
		stranger.post(path + "/confirm", YES).refused(404, "NOT_FOUND");
		stranger.delete(path).refused(404, "NOT_FOUND");
	}

	/** Mira invites Kai while Ana's invite is claimed by Mira's account in parallel: at most one couple may result. */
	@Test
	void simultaneousConfirmationsCannotPutOnePersonInTwoCouples() throws Exception {
		for (int round = 0; round < 5; round++) {
			cleanSlate();
			var mira = person("mira");
			var kai = person("kai");
			var ana = person("ana");
			var first = mira.post("/v1/invites", null).ok().body();
			kai.post("/v1/invites/claim", Map.of("code", first.get("code").asString())).ok();
			// Claiming closes Mira's other invites through the API, so build the overlap directly.
			var second = ana.post("/v1/invites", null).ok().body();
			db.sql("update invites set claimant_id = (select id from users where email = 'mira@example.com') where id = ?::uuid")
					.param(second.get("inviteId").asString()).update();
			var one = "/v1/invites/" + first.get("inviteId").asString() + "/confirm";
			var two = "/v1/invites/" + second.get("inviteId").asString() + "/confirm";
			kai.post(one, YES).ok();
			ana.post(two, YES).ok();

			try (var pool = Executors.newFixedThreadPool(2)) {
				var results = pool.invokeAll(List.<Callable<Reply>>of(() -> mira.post(one, YES), () -> mira.post(two, YES)));
				var statuses = List.of(results.get(0).get().status(), results.get(1).get().status());
				assertThat(statuses).containsOnlyOnce(200);
			}
			assertThat(db.sql("select count(*) from couples").query(Integer.class).single()).isEqualTo(1);
		}
	}

	@Test
	void bothConfirmingAtOnceMakesExactlyOneCouple() throws Exception {
		for (int round = 0; round < 5; round++) {
			cleanSlate();
			var mira = person("mira");
			var kai = person("kai");
			var invite = mira.post("/v1/invites", null).ok().body();
			kai.post("/v1/invites/claim", Map.of("code", invite.get("code").asString())).ok();
			var confirm = "/v1/invites/" + invite.get("inviteId").asString() + "/confirm";
			try (var pool = Executors.newFixedThreadPool(2)) {
				for (var reply : pool.invokeAll(List.<Callable<Reply>>of(() -> mira.post(confirm, YES), () -> kai.post(confirm, YES)))) {
					reply.get().ok();
				}
			}
			assertThat(db.sql("select count(*) from couples").query(Integer.class).single()).isEqualTo(1);
			mira.get("/v1/pair").ok();
		}
	}

	@Test
	void pairedPeopleCannotInviteOrClaim() {
		var mira = person("mira");
		var kai = person("kai");
		var third = person("third");
		pair(mira, kai);
		mira.post("/v1/invites", null).refused(409, "ALREADY_PAIRED");
		var code = third.post("/v1/invites", null).ok().body().get("code").asString();
		kai.post("/v1/invites/claim", Map.of("code", code)).refused(409, "ALREADY_PAIRED");
	}
}
