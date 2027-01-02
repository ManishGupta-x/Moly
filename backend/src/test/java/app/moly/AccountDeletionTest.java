package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springframework.http.HttpMethod;
import org.springframework.test.util.ReflectionTestUtils;

class AccountDeletionTest extends ApiTest {

	@Autowired
	ApplicationContext context;

	private Reply delete(Person person, String code) {
		return call(HttpMethod.DELETE, "/v1/me", person.token, Map.of("code", code), null);
	}

	private void delete(Person person) {
		person.post("/v1/me/deletion-code", null).ok();
		delete(person, mailedCode()).ok();
	}

	private void housekeeping() {
		ReflectionTestUtils.invokeMethod(context.getBean("housekeeping"), "purge");
	}

	private UUID id(String name) {
		return db.sql("select id from users where email = ?").param(name + "@example.com").query(UUID.class).single();
	}

	/** Every table that contains one of the words anywhere in a row. New tables are covered without changing this. */
	private List<String> tablesWith(Object... words) {
		return db.sql("select tablename from pg_tables where schemaname = 'public' order by tablename").query(String.class).list()
				.stream().filter(table -> {
					for (var word : words) {
						if (db.sql("select count(*) from " + table + " t where t::text ilike ?").param("%" + word + "%")
								.query(Integer.class).single() > 0) {
							return true;
						}
					}
					return false;
				}).toList();
	}

	@Test
	void endsThePairAndEveryTokenAtOnce() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "MISSING_YOU").ok();
		mira.send(pairId, "HUG").ok();
		var mirasWidget = mira.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		var kaisWidget = kai.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		var tablet = signIn("mira@example.com");
		db.sql("delete from outbox").update();

		mira.post("/v1/me/deletion-code", null).ok();
		var code = mailedCode();
		var answer = delete(mira, code).ok().body();
		assertThat(answer.get("eraseAfter").asString()).isEqualTo(TestClock.NOW.get().plus(Duration.ofDays(7)).toString());

		mira.get("/v1/me").refused(401, "SESSION_EXPIRED");
		get("/v1/widget/snapshot", mirasWidget).refused(401, "SESSION_EXPIRED");
		get("/v1/me", tablet.get("accessToken").asString()).refused(401, "SESSION_EXPIRED");
		post("/v1/auth/refresh", null, Map.of("refreshToken", mira.refreshToken)).refused(401, "SESSION_EXPIRED");
		delete(mira, code).refused(401, "SESSION_EXPIRED"); // a retry after a lost answer changes nothing

		kai.get("/v1/pair").refused(404, "NOT_PAIRED");
		get("/v1/widget/snapshot", kaisWidget).refused(404, "NOT_PAIRED");
		assertThat(db.sql("select recipient_id from outbox").query(UUID.class).list()).as("kai's phone is told").containsExactly(id("kai"));
		assertThat(tablesWith("MISSING_YOU", "HUG")).isEmpty();
		pair(kai, person("new")); // free to pair again
	}

	@Test
	void needsTheEmailedCodeAndLimitsGuesses() {
		var mira = person("mira");
		mira.post("/v1/me/deletion-code", null).ok();
		var right = mailedCode();
		var wrong = right.equals("000000") ? "000001" : "000000";
		for (int i = 0; i < 5; i++) {
			delete(mira, wrong).refused(422, "CODE_INVALID");
		}
		delete(mira, right).refused(422, "CODE_INVALID");
		delete(mira, "").refused(422, "INVALID_INPUT");
		mira.get("/v1/me").ok();
		call(HttpMethod.DELETE, "/v1/me", null, Map.of("code", right), null).refused(401, "SESSION_EXPIRED");
	}

	@Test
	void someoneElsesCodeDeletesNobody() {
		var mira = person("mira");
		var kai = person("kai");
		kai.post("/v1/me/deletion-code", null).ok();
		delete(mira, mailedCode()).refused(422, "CODE_INVALID");
		mira.get("/v1/me").ok();
		kai.get("/v1/me").ok();
	}

	@Test
	void signingInWithinAWeekKeepsTheAccountButNotThePair() {
		var mira = person("mira");
		var kai = person("kai");
		pair(mira, kai);
		var before = id("mira");
		delete(mira);
		pass(Duration.ofDays(7).minusMinutes(1));
		housekeeping();
		var back = signIn("mira@example.com");
		assertThat(back.get("deletionCancelled").asBoolean()).isTrue();
		var token = back.get("accessToken").asString();
		assertThat(get("/v1/me", token).ok().body().get("nickname").asString()).isEqualTo("mira");
		get("/v1/pair", token).refused(404, "NOT_PAIRED");

		pass(Duration.ofDays(8));
		housekeeping();
		assertThat(id("mira")).as("no longer waiting to be erased").isEqualTo(before);
		assertThat(signIn("mira@example.com").get("deletionCancelled").asBoolean()).isFalse();
	}

	@Test
	void nothingPersonalIsLeftAfterAWeekAndOthersKeepEverything() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.saveCharacter("Mirabelle", Map.of("skin", "cocoa")).ok();
		mira.share(pairId, "MISSING_YOU").ok();
		mira.send(pairId, "HUG").ok();
		mira.post("/v1/me/widget-token", null).ok();
		call(HttpMethod.PUT, "/v1/me/device", mira.token, Map.of("platform", "ANDROID", "token", "push-token"), null).ok();
		var gone = id("mira");
		assertThat(tablesWith(gone, "Mirabelle", "mira@")).contains("characters", "confirmations", "current_status", "events",
				"interactions", "invites", "members", "outbox", "requests", "security_audit", "sessions", "users");

		var ann = person("ann");
		var ben = person("ben");
		var others = pair(ann, ben);
		ann.share(others, "BUSY").ok();

		delete(mira);
		assertThat(ben.get("/v1/pair").ok().body().at("/partner/status/kind").asString()).isEqualTo("BUSY");
		pass(Duration.ofDays(7).plusMinutes(1));
		housekeeping();
		assertThat(tablesWith("Mirabelle", "mira@")).isEmpty();
		assertThat(tablesWith(gone)).as("only the random id, without a name, for 30 days").containsExactlyInAnyOrder("erased_users", "security_audit");
		pass(Duration.ofDays(30));
		housekeeping();
		assertThat(tablesWith(gone)).isEmpty();
		assertThat(ben.refreshed().get("/v1/pair").ok().body().at("/partner/nickname").asString()).isEqualTo("ann");

		var fresh = signIn("mira@example.com");
		assertThat(get("/v1/me", fresh.get("accessToken").asString()).ok().body().get("nickname").isNull()).isTrue();
	}

	@Test
	void anInviteCannotPairWithSomeoneWhoIsLeaving() {
		var mira = person("mira");
		var kai = person("kai");
		var invite = mira.post("/v1/invites", null).ok().body();
		var path = "/v1/invites/" + invite.get("inviteId").asString();
		kai.post("/v1/invites/claim", Map.of("code", invite.get("code").asString())).ok();
		mira.post(path + "/confirm", Map.of("consent", true)).ok();
		delete(mira);
		kai.get(path).refused(404, "NOT_FOUND");
		kai.post(path + "/confirm", Map.of("consent", true)).refused(404, "NOT_FOUND");
		kai.get("/v1/pair").refused(404, "NOT_PAIRED");
	}
}
