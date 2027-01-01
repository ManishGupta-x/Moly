package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;

class PairTest extends ApiTest {

	@Test
	void aMomentReachesThePartnerInBothDirections() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		var mine = mira.share(pairId, "MISSING_YOU").ok().body();
		assertThat(mine.at("/me/status/kind").asString()).isEqualTo("MISSING_YOU");
		assertThat(kai.get("/v1/pair").ok().body().at("/partner/status/kind").asString()).isEqualTo("MISSING_YOU");
		kai.share(pairId, "SLEEPING").ok();
		assertThat(mira.get("/v1/pair").ok().body().at("/partner/status/kind").asString()).isEqualTo("SLEEPING");
	}

	private Reply own(Person person, UUID pairId, Object title, Object sign) {
		var body = new HashMap<String, Object>(Map.of("pairId", pairId, "kind", "OWN"));
		body.put("title", title);
		body.put("sign", sign);
		return call(HttpMethod.PUT, "/v1/pair/status", person.token, body, newKey());
	}

	@Test
	void aMomentOfOnesOwnHasANameAndASign() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		for (var sign : new String[] { "eating", "\uD83C\uDF73", "\u2764\uFE0F", "\uD83C\uDDEE\uD83C\uDDF3",
				"\uD83D\uDC69\u200D\u2764\uFE0F\u200D\uD83D\uDC68" }) {
			own(mira, pairId, " Cooking for us ", sign).ok();
			var seen = kai.get("/v1/pair").ok().body().at("/partner/status");
			assertThat(seen.get("kind").asString()).isEqualTo("OWN");
			assertThat(seen.get("title").asString()).isEqualTo("Cooking for us");
			assertThat(seen.get("sign").asString()).isEqualTo(sign);
		}
		// Nothing of it stays behind.
		mira.share(pairId, "AWAKE").ok();
		assertThat(kai.get("/v1/pair").body().at("/partner/status/title").isNull()).isTrue();
		own(mira, pairId, "Cooking", "eating").ok();
		mira.delete("/v1/pair/status?pairId=" + pairId).ok();
		assertThat(db.sql("select count(*) from current_status where title is not null or sign is not null")
				.query(Integer.class).single()).isZero();
	}

	@Test
	void aNameOrSignThatNobodyCouldShowIsRefused() {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		own(mira, pairId, null, "eating").refused(422, "INVALID_INPUT");
		own(mira, pairId, "  ", "eating").refused(422, "INVALID_INPUT");
		own(mira, pairId, "x".repeat(21), "eating").refused(422, "INVALID_INPUT");
		own(mira, pairId, "two\nlines", "eating").refused(422, "INVALID_INPUT");
		for (var sign : new String[] { null, "", "A", "../eating", "a word", "7", "\uD83C\uDF73 hi" }) {
			own(mira, pairId, "Cooking", sign).refused(422, "INVALID_INPUT");
		}
		call(HttpMethod.PUT, "/v1/pair/status", mira.token, Map.of("pairId", pairId, "kind", "AWAKE", "title", "Up", "sign", "awake"),
				newKey()).refused(422, "INVALID_INPUT");
	}

	@Test
	void statusExpiresWithoutAnyoneActing() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "FREE_FOR_CALL").ok();
		pass(Duration.ofMinutes(29));
		assertThat(kai.get("/v1/pair").body().at("/partner/status/kind").asString()).isEqualTo("FREE_FOR_CALL");
		pass(Duration.ofMinutes(1));
		assertThat(kai.refreshed().get("/v1/pair").ok().body().at("/partner/status").isNull()).isTrue();
	}

	@Test
	void aHugLeavesBusyInPlaceAndExpires() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "BUSY").ok();
		var after = mira.send(pairId, "HUG").ok().body();
		assertThat(after.at("/me/status/kind").asString()).isEqualTo("BUSY");
		assertThat(after.at("/reaction").isNull()).as("senders don't see their own gesture as incoming").isTrue();
		assertThat(kai.get("/v1/pair").body().at("/reaction/kind").asString()).isEqualTo("HUG");
		pass(Duration.ofHours(4));
		assertThat(kai.refreshed().get("/v1/pair").ok().body().at("/reaction").isNull()).isTrue();
	}

	@Test
	void replyingToAPassedCallWindowIsRefused() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "FREE_FOR_CALL").ok();
		var version = kai.get("/v1/pair").body().at("/partner/status/version").asLong();
		var reply = Map.of("pairId", pairId, "kind", "FREE_NOW", "replyToVersion", version);
		call(HttpMethod.POST, "/v1/pair/interactions", kai.token, reply, newKey()).ok();
		pass(Duration.ofMinutes(30));
		call(HttpMethod.POST, "/v1/pair/interactions", kai.refreshed().token, reply, newKey()).refused(409, "MOMENT_PASSED");
	}

	@Test
	void retriesApplyOnceAndReusedKeysAreRefused() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		var key = newKey();
		var first = mira.share(pairId, "AWAKE", key).ok().body();
		pass(Duration.ofSeconds(5));
		var retry = mira.share(pairId, "AWAKE", key).ok().body();
		assertThat(retry.get("revision")).isEqualTo(first.get("revision"));
		assertThat(retry.at("/me/status/createdAt")).isEqualTo(first.at("/me/status/createdAt"));
		mira.share(pairId, "BUSY", key).refused(422, "REQUEST_ID_REUSED");
		mira.share(pairId, "BUSY", "short").refused(422, "INVALID_INPUT");
	}

	@Test
	void aStaleVersionFromAnotherDeviceIsRefused() {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		var body = new HashMap<String, Object>(Map.of("pairId", pairId, "kind", "AWAKE", "expectedVersion", 0));
		call(HttpMethod.PUT, "/v1/pair/status", mira.token, body, newKey()).ok();
		call(HttpMethod.PUT, "/v1/pair/status", mira.token, body, newKey()).refused(409, "STATUS_CHANGED");
		body.put("expectedVersion", 1);
		call(HttpMethod.PUT, "/v1/pair/status", mira.token, body, newKey()).ok();
	}

	@Test
	void pausingWithdrawsEverythingWithoutTellingThePartner() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "MISSING_YOU").ok();
		mira.send(pairId, "KISS").ok();
		assertThat(mira.pause(pairId, true).ok().body().at("/me/paused").asBoolean()).isTrue();
		var seen = kai.get("/v1/pair").body();
		assertThat(seen.at("/partner/status").isNull()).isTrue();
		assertThat(seen.at("/reaction").isNull()).isTrue();
		assertThat(seen.get("partner").has("paused")).isFalse();
		mira.share(pairId, "AWAKE").refused(409, "SHARING_PAUSED");
		mira.send(pairId, "HUG").refused(409, "SHARING_PAUSED");
		assertThat(mira.pause(pairId, false).ok().body().at("/me/status").isNull()).as("resuming starts empty").isTrue();
	}

	@Test
	void anUnrelatedAccountCannotReadOrWrite() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "MISSING_YOU").ok();
		var stranger = person("stranger");
		stranger.get("/v1/pair").refused(404, "NOT_PAIRED");
		stranger.share(pairId, "AWAKE").refused(404, "NOT_PAIRED");
		stranger.send(pairId, "HUG").refused(404, "NOT_PAIRED");
		stranger.delete("/v1/pair?pairId=" + pairId).refused(404, "NOT_PAIRED");

		// A member of another couple gets no further by naming this pair.
		var other = person("other");
		pair(stranger, other);
		stranger.share(pairId, "AWAKE").refused(409, "PAIR_CHANGED");
		stranger.delete("/v1/pair?pairId=" + pairId).refused(404, "NOT_PAIRED");
		assertThat(stranger.get("/v1/pair").body().at("/partner/nickname").asString()).isEqualTo("other");
		assertThat(kai.get("/v1/pair").body().at("/partner/status/kind").asString()).isEqualTo("MISSING_YOU");
	}

	@Test
	void theDayTheyCountFromIsOneForBoth() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		assertThat(mira.get("/v1/pair").ok().body().at("/togetherSince").isNull()).isTrue();
		var before = mira.get("/v1/pair").body().at("/revision").asLong();
		var after = anniversary(mira, pairId, "2024-02-29").ok().body();
		assertThat(after.at("/togetherSince").asString()).isEqualTo("2024-02-29");
		assertThat(after.at("/revision").asLong()).as("so the partner's phone hears about it").isGreaterThan(before);
		assertThat(kai.get("/v1/pair").ok().body().at("/togetherSince").asString()).isEqualTo("2024-02-29");
		anniversary(kai, pairId, "2999-01-01").refused(422, "INVALID_INPUT");
		anniversary(kai, pairId, "1066-10-14").refused(422, "INVALID_INPUT");
		anniversary(kai, pairId, "someday").refused(422, "INVALID_INPUT");
		assertThat(anniversary(kai, pairId, null).ok().body().at("/togetherSince").isNull()).isTrue();
		assertThat(mira.get("/v1/pair").body().at("/togetherSince").isNull()).isTrue();
	}

	private Reply anniversary(Person who, UUID pairId, String date) {
		var body = new HashMap<String, Object>();
		body.put("pairId", pairId);
		body.put("date", date);
		return call(HttpMethod.PUT, "/v1/pair/anniversary", who.token, body, newKey());
	}

	@Test
	void aWidgetCanSendAHugOrSayHiAndNothingElse() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "MISSING_YOU").ok();
		var widget = kai.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		assertThat(get("/v1/widget/snapshot", widget).ok().body().at("/canSend").asBoolean()).isTrue();

		var key = newKey();
		var body = Map.of("pairId", pairId, "kind", "HUG");
		call(HttpMethod.POST, "/v1/widget/gesture", widget, body, key).ok();
		call(HttpMethod.POST, "/v1/widget/gesture", widget, body, key).ok(); // the answer got lost, the widget asks again
		assertThat(db.sql("select count(*) from interactions").query(Integer.class).single()).isEqualTo(1);
		var theirs = mira.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		assertThat(get("/v1/widget/snapshot", theirs).ok().body().at("/reaction/kind").asString()).isEqualTo("HUG");
		assertThat(mira.get("/v1/pair").body().at("/partner/status").isNull()).isTrue(); // a hug is not a moment

		pass(Duration.ofSeconds(1));
		call(HttpMethod.POST, "/v1/widget/gesture", widget, Map.of("pairId", pairId, "kind", "HI"), newKey()).ok();
		assertThat(mira.get("/v1/pair").body().at("/reaction/kind").asString()).isEqualTo("HI");
		call(HttpMethod.POST, "/v1/widget/gesture", widget, Map.of("pairId", pairId, "kind", "KISS"), newKey())
				.refused(422, "INVALID_INPUT");
		call(HttpMethod.POST, "/v1/pair/interactions", widget, Map.of("pairId", pairId, "kind", "KISS"), newKey())
				.refused(403, "FORBIDDEN");
		call(HttpMethod.POST, "/v1/widget/gesture", kai.token, body, newKey()).refused(403, "FORBIDDEN"); // the app has its own way
		call(HttpMethod.PUT, "/v1/pair/sharing", kai.token, Map.of("pairId", pairId, "paused", true), newKey()).ok();
		assertThat(get("/v1/widget/snapshot", widget).ok().body().at("/canSend").asBoolean()).isFalse();
		call(HttpMethod.POST, "/v1/widget/gesture", widget, body, newKey()).refused(409, "SHARING_PAUSED");
	}

	@Test
	void disconnectingEndsReadsAndErasesContentForBoth() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		var widget = kai.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		mira.share(pairId, "MISSING_YOU").ok();
		mira.send(pairId, "HUG").ok();
		mira.delete("/v1/pair?pairId=" + pairId).ok();
		mira.delete("/v1/pair?pairId=" + pairId).ok(); // a retry is harmless

		mira.get("/v1/pair").refused(404, "NOT_PAIRED");
		kai.get("/v1/pair").refused(404, "NOT_PAIRED");
		get("/v1/widget/snapshot", widget).refused(404, "NOT_PAIRED");
		kai.share(pairId, "AWAKE").refused(404, "NOT_PAIRED");
		for (var table : new String[] { "current_status", "interactions", "events" }) {
			assertThat(db.sql("select count(*) from " + table).query(Integer.class).single()).as(table).isZero();
		}
	}

	@Test
	void pairingAgainNeedsFreshConsentAndRejectsWritesFromTheOldPair() {
		var mira = person("mira");
		var kai = person("kai");
		UUID old = pair(mira, kai);
		kai.delete("/v1/pair?pairId=" + old).ok();
		UUID fresh = pair(mira, kai);
		assertThat(fresh).isNotEqualTo(old);
		mira.share(old, "AWAKE").refused(409, "PAIR_CHANGED");
		assertThat(kai.get("/v1/pair").body().at("/partner/status").isNull()).isTrue();
	}

	@Test
	void changesQueueOneCoalescedHintForThePartner() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		mira.share(pairId, "AWAKE").ok();
		mira.share(pairId, "BUSY").ok();
		mira.saveCharacter("Mira", Map.of("skin", "cocoa")).ok();
		assertThat(db.sql("""
				select count(*) from outbox o join users u on u.id = o.recipient_id
				where u.email = 'kai@example.com' and o.done_at is null""").query(Integer.class).single()).isEqualTo(1);
		assertThat(kai.get("/v1/pair").body().at("/partner/look/skin").asString()).isEqualTo("cocoa");
	}
}
