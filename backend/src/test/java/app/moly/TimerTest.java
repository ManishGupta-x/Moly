package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;

/** Moments with an end that can be moved. */
class TimerTest extends ApiTest {

	private static Instant time(Reply reply, String at) {
		return Instant.parse(reply.ok().body().at(at).asString());
	}

	private static long version(Reply reply) {
		return reply.ok().body().at("/me/status/version").asLong();
	}

	private Reply meeting(Person person, UUID pairId, int minutes) {
		return call(HttpMethod.PUT, "/v1/pair/status", person.token,
				Map.of("pairId", pairId, "kind", "IN_MEETING", "durationMinutes", minutes), newKey()).ok();
	}

	private Reply change(Person person, UUID pairId, long version, Map<String, Object> how, String key) {
		var body = new HashMap<>(how);
		body.put("pairId", pairId);
		body.put("expectedVersion", version);
		return call(HttpMethod.PATCH, "/v1/pair/status", person.token, body, key);
	}

	@Test
	void theExampleFromThePlan() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		var four = Instant.parse("2026-12-29T16:00:00Z");
		// Sessions were made just now, so the clock may only move on from here.
		var start = TestClock.NOW.get();
		var shared = meeting(mira, pairId, 30);
		assertThat(time(shared, "/me/status/expiresAt")).isEqualTo(start.plus(Duration.ofMinutes(30)));

		pass(Duration.ofMinutes(12).plusSeconds(35));
		var longer = change(mira, pairId, version(shared), Map.of("extendMinutes", 15), newKey());
		assertThat(four.plus(Duration.between(start, time(longer, "/me/status/expiresAt")))).isEqualTo("2026-12-29T16:45:00Z");
		assertThat(time(longer, "/me/status/createdAt")).as("when it was shared stays").isEqualTo(start);

		pass(Duration.ofMinutes(17).plusSeconds(25)); // 16:30, the old end
		assertThat(kai.refreshed().get("/v1/pair").body().at("/partner/status/kind").asString()).isEqualTo("IN_MEETING");
		pass(Duration.ofMinutes(15)); // 16:45
		assertThat(kai.refreshed().get("/v1/pair").ok().body().at("/partner/status").isNull()).isTrue();
	}

	@Test
	void repeatingARequestAddsTheTimeOnce() {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		var shared = meeting(mira, pairId, 30);
		var key = newKey();
		var once = change(mira, pairId, version(shared), Map.of("extendMinutes", 15), key).ok();
		var again = change(mira, pairId, version(shared), Map.of("extendMinutes", 15), key).ok();
		assertThat(again.body().at("/me/status")).isEqualTo(once.body().at("/me/status"));
		assertThat(again.body().get("revision")).isEqualTo(once.body().get("revision"));
		change(mira, pairId, version(shared), Map.of("extendMinutes", 30), key).refused(422, "REQUEST_ID_REUSED");
		change(mira, pairId, version(shared), Map.of("extendMinutes", 15), newKey()).refused(409, "STATUS_CHANGED");
	}

	@Test
	void twoPhonesAtOnceExtendOnce() throws Exception {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		var version = version(meeting(mira, pairId, 30));
		Callable<Reply> extend = () -> change(mira, pairId, version, Map.of("extendMinutes", 15), newKey());
		try (var phones = Executors.newFixedThreadPool(2)) {
			var codes = phones.invokeAll(List.of(extend, extend)).stream().map(f -> f.resultNow().status()).sorted().toList();
			assertThat(codes).containsExactly(200, 409);
		}
	}

	@Test
	void anEndCanBeSetButNotInThePastOrBeyondADay() {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		var now = TestClock.NOW.get();
		var shared = meeting(mira, pairId, 30);
		var v = version(shared);
		change(mira, pairId, v, Map.of("expiresAt", now.minusSeconds(1).toString()), newKey()).refused(422, "END_PASSED");
		change(mira, pairId, v, Map.of("expiresAt", now.plus(Duration.ofHours(25)).toString()), newKey()).refused(422, "LIMIT_REACHED");
		change(mira, pairId, v, Map.of("extendMinutes", 1440), newKey()).refused(422, "LIMIT_REACHED");
		change(mira, pairId, v, Map.of(), newKey()).refused(422, "INVALID_INPUT");
		change(mira, pairId, v, Map.of("extendMinutes", 5, "expiresAt", now.plusSeconds(600).toString()), newKey())
				.refused(422, "INVALID_INPUT");
		var sooner = change(mira, pairId, v, Map.of("expiresAt", now.plus(Duration.ofMinutes(10)).toString()), newKey());
		assertThat(time(sooner, "/me/status/expiresAt")).isEqualTo(now.plus(Duration.ofMinutes(10)));
		var day = change(mira, pairId, v + 1, Map.of("expiresAt", now.plus(Duration.ofHours(24)).toString()), newKey());
		assertThat(time(day, "/me/status/expiresAt")).isEqualTo(now.plus(Duration.ofHours(24)));
	}

	@Test
	void nothingRunningNothingToExtend() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		change(mira, pairId, 0, Map.of("extendMinutes", 15), newKey()).refused(409, "STATUS_CHANGED");
		var v = version(meeting(mira, pairId, 5));
		change(kai, pairId, v, Map.of("extendMinutes", 15), newKey()).refused(409, "STATUS_CHANGED");
		change(person("stranger"), pairId, v, Map.of("extendMinutes", 15), newKey()).refused(404, "NOT_PAIRED");
		pass(Duration.ofMinutes(5));
		change(mira, pairId, v, Map.of("extendMinutes", 15), newKey()).refused(409, "STATUS_CHANGED");
		var again = version(meeting(mira, pairId, 30));
		mira.pause(pairId, true).ok();
		change(mira, pairId, again, Map.of("extendMinutes", 15), newKey()).refused(409, "SHARING_PAUSED");
	}

	@Test
	void endNowOnlyEndsWhatIsOnScreen() {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		var old = version(meeting(mira, pairId, 30));
		mira.share(pairId, "NEED_HUG").ok();
		mira.delete("/v1/pair/status?pairId=" + pairId + "&expectedVersion=" + old).refused(409, "STATUS_CHANGED");
		assertThat(mira.get("/v1/pair").body().at("/me/status/kind").asString()).isEqualTo("NEED_HUG");
		mira.delete("/v1/pair/status?pairId=" + pairId + "&expectedVersion=" + (old + 1)).ok();
		mira.share(pairId, "STUDYING").ok();
		var after = mira.delete("/v1/pair/status?pairId=" + pairId).ok(); // apps from before don't send a version
		assertThat(after.body().at("/me/status").isNull()).isTrue();
	}

	@Test
	void everyMomentCanBeSharedAndIsAnnounced() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		var kinds = mira.get("/v1/pair").body().get("statusKinds");
		assertThat(kinds).hasSize(20);
		for (var kind : kinds) {
			var body = new HashMap<String, Object>(Map.of("pairId", pairId, "kind", kind.asString()));
			if (kind.asString().equals("OWN")) {
				body.putAll(Map.of("title", "Cooking", "sign", "eating"));
			}
			call(HttpMethod.PUT, "/v1/pair/status", mira.token, body, newKey()).ok();
			assertThat(kai.get("/v1/pair").body().at("/partner/status/kind")).isEqualTo(kind);
		}
	}

	@Test
	void aMomentFromANewerServerIsReadAsNothing() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "AWAKE").ok();
		db.sql("alter table current_status drop constraint current_status_kind_check").update();
		try {
			db.sql("update current_status set kind = 'DANCING'").update();
			assertThat(kai.get("/v1/pair").ok().body().at("/partner/status").isNull()).isTrue();
			mira.share(pairId, "BUSY").ok();
		} finally {
			db.sql("update current_status set kind = 'AWAKE' where kind = 'DANCING'").update();
			db.sql("""
					alter table current_status add constraint current_status_kind_check check (kind in ('AWAKE', 'SLEEPING',
					  'MISSING_YOU', 'FREE_FOR_CALL', 'BUSY', 'IN_MEETING', 'STUDYING', 'FOCUSING', 'ON_MY_WAY', 'TAKING_BREAK',
					  'NEED_HUG', 'THINKING_OF_YOU', 'LOVE_YOU', 'EATING', 'WORKING_OUT', 'WATCHING', 'UNWELL',
					  'TRAVELLING', 'GAMING', 'OWN'))""").update();
		}
	}
}
