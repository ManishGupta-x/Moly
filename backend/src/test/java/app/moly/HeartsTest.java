package app.moly;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springframework.http.HttpMethod;
import org.springframework.test.util.ReflectionTestUtils;
import tools.jackson.databind.JsonNode;

/** What people earn, when a day counts, and that nothing counts twice. */
class HeartsTest extends ApiTest {

	private static final String INDIA = "Asia/Kolkata";

	@Autowired
	ApplicationContext context;

	private void housekeeping() {
		ReflectionTestUtils.invokeMethod(context.getBean("housekeeping"), "purge");
	}

	/** The clock of the person, wherever they are. */
	private static void at(String local, String zone) {
		TestClock.NOW.set(LocalDateTime.parse(local).atZone(ZoneId.of(zone)).toInstant());
	}

	/** Signs in anew: days go by in these tests, and a session would have run out. */
	private Person again(Person person) {
		db.sql("delete from rate_limits").update();
		var tokens = signIn(person.name + "@example.com");
		person.token = tokens.get("accessToken").asString();
		person.refreshToken = tokens.get("refreshToken").asString();
		return person;
	}

	private JsonNode visit(Person person, String zone) {
		return person.post("/v1/hearts/check-in", Map.of("zone", zone)).ok().body();
	}

	private JsonNode visitAt(Person person, String local, String zone) {
		at(local, zone);
		return visit(again(person), zone);
	}

	private Reply collect(Person person, String achievement) {
		return person.post("/v1/hearts/collect", Map.of("achievement", achievement));
	}

	private static String summary(JsonNode hearts) {
		return hearts.get("balance").asInt() + " Hearts, day " + hearts.get("streak").asInt() + ", best " + hearts.get("best").asInt();
	}

	private static int progress(JsonNode hearts, String id) {
		for (var achievement : hearts.get("achievements")) {
			if (achievement.get("id").asString().equals(id)) {
				return achievement.get("progress").asInt();
			}
		}
		throw new AssertionError(id);
	}

	private static boolean reached(JsonNode hearts, String id) {
		for (var achievement : hearts.get("achievements")) {
			if (achievement.get("id").asString().equals(id)) {
				return !achievement.get("reachedAt").isNull();
			}
		}
		throw new AssertionError(id);
	}

	/** After every test, for everybody: what someone has is exactly what was booked. */
	@AfterEach
	void everyBalanceIsTheSumOfItsEntries() {
		assertThat(db.sql("""
				select count(*) from wallets w where balance <> (select coalesce(sum(amount), 0) from heart_entries e where e.user_id = w.user_id)""")
				.query(Integer.class).single()).isZero();
	}

	@Test
	void someoneNewHasNothingAndTheFirstVisitOfADayEarnsTen() {
		at("2027-03-01T09:00", INDIA);
		var mira = person("mira");
		var before = mira.get("/v1/hearts").ok().body();
		assertThat(summary(before)).isEqualTo("0 Hearts, day 0, best 0");
		assertThat(before.get("earnedToday").asInt()).isZero();
		assertThat(before.at("/waiting/day").asInt() + " " + before.at("/waiting/hearts").asInt()).as("it waits to be collected").isEqualTo("1 10");
		assertThat(db.sql("select count(*) from wallets").query(Integer.class).single()).as("looking keeps nothing").isZero();

		var first = visit(mira, INDIA);
		assertThat(summary(first)).isEqualTo("10 Hearts, day 1, best 1");
		assertThat(first.get("returned").asBoolean()).as("the very first day is no return").isFalse();
		assertThat(first.get("waiting").isNull()).isTrue();
		pass(Duration.ofMinutes(20));
		assertThat(visit(mira, INDIA)).isEqualTo(first);
		assertThat(mira.get("/v1/hearts").ok().body()).isEqualTo(first);
	}

	@Test
	void everySeventhDayBringsThirtyMoreAndTheFirstWeekWaitsToBeCollected() {
		at("2027-03-01T08:00", INDIA);
		var mira = person("mira");
		var balances = new ArrayList<Integer>();
		for (var day = 1; day <= 15; day++) {
			var now = visitAt(mira, "2027-03-%02dT21:30".formatted(day), INDIA);
			assertThat(now.get("streak").asInt()).isEqualTo(day);
			assertThat(now.get("earnedToday").asInt()).isEqualTo(day % 7 == 0 ? 40 : 10);
			assertThat(progress(now, "week")).isEqualTo(Math.min(day, 7));
			assertThat(reached(now, "week")).isFalse();
			balances.add(now.get("balance").asInt());
		}
		assertThat(balances).containsExactly(10, 20, 30, 40, 50, 60, 100, 110, 120, 130, 140, 150, 160, 200, 210);
		assertThat(collect(mira, "week").ok().body().get("balance").asInt()).isEqualTo(230);
	}

	@Test
	void aMissedDayBeginsAgainAndTakesNothingAway() {
		at("2027-03-01T08:00", INDIA);
		var mira = person("mira");
		for (var day = 1; day <= 3; day++) {
			visitAt(mira, "2027-03-0%dT08:00".formatted(day), INDIA);
		}
		at("2027-03-05T00:09", INDIA);
		var missed = again(mira).get("/v1/hearts?zone=Asia/Kolkata").ok().body();
		assertThat(summary(missed)).as("said before anything is collected").isEqualTo("30 Hearts, day 0, best 3");
		assertThat(missed.at("/waiting/day").asInt()).isEqualTo(1);
		var back = visitAt(mira, "2027-03-05T00:10", INDIA);
		assertThat(summary(back)).isEqualTo("40 Hearts, day 1, best 3");
		assertThat(back.get("returned").asBoolean()).isTrue();
		assertThat(visitAt(mira, "2027-03-06T23:50", INDIA).get("returned").asBoolean()).isFalse();
	}

	@Test
	void aDayBeginsAtMidnightWhereThePersonIs() {
		at("2027-03-01T23:58", INDIA);
		var mira = person("mira");
		assertThat(summary(visit(mira, INDIA))).isEqualTo("10 Hearts, day 1, best 1");
		pass(Duration.ofSeconds(119));
		assertThat(summary(visit(mira, INDIA))).isEqualTo("10 Hearts, day 1, best 1");
		pass(Duration.ofSeconds(1));
		assertThat(summary(visit(mira, INDIA))).isEqualTo("20 Hearts, day 2, best 2");
		// Almost two days later, but the day after tomorrow.
		assertThat(summary(visitAt(mira, "2027-03-03T23:59", INDIA))).isEqualTo("30 Hearts, day 3, best 3");
	}

	@Test
	void daysWith23And25HoursCountLikeAnyOther() {
		var berlin = "Europe/Berlin";
		at("2027-03-27T23:30", berlin);
		var mira = person("mira");
		visit(mira, berlin);
		assertThat(visitAt(mira, "2027-03-28T00:30", berlin).get("streak").asInt()).isEqualTo(2);
		assertThat(visitAt(mira, "2027-03-28T23:30", berlin).get("streak").asInt()).isEqualTo(2);
		assertThat(visitAt(mira, "2027-03-29T00:01", berlin).get("streak").asInt()).isEqualTo(3);

		at("2027-10-30T12:00", berlin);
		var kai = person("kai");
		visit(kai, berlin);
		assertThat(visitAt(kai, "2027-10-31T00:10", berlin).get("streak").asInt()).isEqualTo(2);
		assertThat(visitAt(kai, "2027-10-31T23:50", berlin).get("streak").asInt()).isEqualTo(2);
		assertThat(visitAt(kai, "2027-11-01T23:50", berlin).get("streak").asInt()).isEqualTo(3);
	}

	@Test
	void travellingNeitherCostsNorEarnsADay() {
		at("2027-03-01T22:00", "America/Los_Angeles");
		var mira = person("mira");
		visit(mira, "America/Los_Angeles");
		// Across the date line: the 2nd of March never happened there.
		var landed = visitAt(mira, "2027-03-03T09:00", "Pacific/Auckland");
		assertThat(summary(landed)).isEqualTo("20 Hearts, day 2, best 2");
		// And back, where it is the 2nd. That day earns nothing, and breaks nothing either.
		assertThat(summary(visitAt(mira, "2027-03-02T20:00", "America/Los_Angeles"))).isEqualTo("20 Hearts, day 2, best 2");
		assertThat(summary(visitAt(mira, "2027-03-03T20:00", "America/Los_Angeles"))).isEqualTo("20 Hearts, day 2, best 2");
		assertThat(summary(visitAt(mira, "2027-03-04T08:00", "America/Los_Angeles"))).isEqualTo("30 Hearts, day 3, best 3");
	}

	@Test
	void changingTheZoneBackAndForthGainsOneDayAtMost() {
		at("2027-03-01T12:00", "UTC");
		var mira = person("mira");
		for (var i = 0; i < 4; i++) {
			for (var zone : new String[] { "Pacific/Kiritimati", "Pacific/Pago_Pago", INDIA, "UTC" }) {
				visit(mira, zone);
			}
		}
		assertThat(mira.get("/v1/hearts").ok().body().get("balance").asInt()).isLessThanOrEqualTo(20);
		// A zone can't bring back a streak that really ended.
		var back = visitAt(mira, "2027-03-09T12:00", "Europe/Berlin");
		assertThat(back.get("streak").asInt()).isEqualTo(1);
	}

	@Test
	void aZoneThatNobodyKnowsIsNoReasonToFail() {
		at("2027-03-01T23:00", INDIA);
		var mira = person("mira");
		visit(mira, INDIA);
		pass(Duration.ofMinutes(61));
		again(mira);
		assertThat(visit(mira, "Mars/Olympus").get("streak").asInt()).as("the zone from before stays").isEqualTo(2);
		mira.post("/v1/hearts/check-in", Map.of("zone", "")).refused(422, "INVALID_INPUT");
		mira.post("/v1/hearts/check-in", Map.of("zone", "x".repeat(65))).refused(422, "INVALID_INPUT");
		mira.post("/v1/hearts/check-in", Map.of()).refused(422, "INVALID_INPUT");
	}

	@Test
	void whatWaitsIsToldByTheClockOfWhereThePhoneIs() {
		at("2027-03-01T21:00", INDIA);
		var mira = person("mira");
		visit(mira, INDIA);
		pass(Duration.ofMinutes(10));
		assertThat(mira.get("/v1/hearts").ok().body().get("waiting").isNull()).isTrue();
		// On Christmas Island it is the 2nd already. Looking changes nothing, however often.
		var there = mira.get("/v1/hearts?zone=Pacific/Kiritimati").ok().body();
		assertThat(there.at("/waiting/day").asInt()).isEqualTo(2);
		assertThat(summary(there)).isEqualTo("10 Hearts, day 1, best 1");
		assertThat(mira.get("/v1/hearts").ok().body().get("waiting").isNull()).isTrue();
		mira.get("/v1/hearts?zone=" + "x".repeat(900)).ok();
		assertThat(mira.get("/v1/hearts?zone=Mars/Olympus").ok().body().get("waiting").isNull()).as("the zone from before").isTrue();
		// The seventh day says what it brings before it is collected.
		for (var day = 2; day <= 6; day++) {
			visitAt(mira, "2027-03-0%dT21:00".formatted(day), INDIA);
		}
		at("2027-03-07T08:00", INDIA);
		var seventh = again(mira).get("/v1/hearts?zone=Asia/Kolkata").ok().body();
		assertThat(seventh.at("/waiting/day").asInt() + " " + seventh.at("/waiting/hearts").asInt()).isEqualTo("7 40");
		assertThat(seventh.get("waiting").has("date")).isFalse();
		assertThat(visit(mira, INDIA).get("earnedToday").asInt()).isEqualTo(40);
	}

	@Test
	void anAchievementIsCollectedOnceAndOnlyWhenItIsReached() throws Exception {
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		collect(mira, "hello").refused(409, "NOT_REACHED");
		collect(mira, "richest").refused(422, "INVALID_INPUT");
		mira.post("/v1/hearts/collect", Map.of()).refused(422, "INVALID_INPUT");
		mira.share(pairId, "AWAKE").ok();
		try (var phones = Executors.newFixedThreadPool(8)) {
			var taps = new ArrayList<Callable<Integer>>();
			for (var i = 0; i < 12; i++) {
				taps.add(() -> collect(mira, "hello").ok().body().get("balance").asInt());
			}
			for (var answer : phones.invokeAll(taps)) {
				assertThat(answer.get()).isEqualTo(10);
			}
		}
	}

	@Test
	void twoPhonesAtOnceEarnOneDay() throws Exception {
		at("2027-03-01T09:00", INDIA);
		var mira = person("mira");
		try (var phones = Executors.newFixedThreadPool(8)) {
			var taps = new ArrayList<Callable<JsonNode>>();
			for (var i = 0; i < 16; i++) {
				taps.add(() -> visit(mira, INDIA));
			}
			for (var answer : phones.invokeAll(taps)) {
				assertThat(summary(answer.get())).isEqualTo("10 Hearts, day 1, best 1");
			}
		}
		assertThat(db.sql("select count(*) from heart_entries").query(Integer.class).single()).isEqualTo(1);
	}

	@Test
	void sharedMomentsCountOncePerKindAndDay() {
		at("2027-03-01T09:00", INDIA);
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		visit(mira, INDIA);
		var key = newKey();
		mira.share(pairId, "AWAKE", key).ok();
		mira.share(pairId, "AWAKE", key).ok(); // the answer got lost
		mira.share(pairId, "AWAKE").ok();
		mira.share(pairId, "BUSY").ok();
		var now = mira.get("/v1/hearts").ok().body();
		assertThat(progress(now, "close")).isEqualTo(2);
		assertThat(reached(now, "hello")).as("its Hearts wait").isFalse();
		assertThat(summary(now)).isEqualTo("10 Hearts, day 1, best 1");
		assertThat(summary(collect(mira, "hello").ok().body())).isEqualTo("20 Hearts, day 1, best 1");
		assertThat(summary(collect(mira, "hello").ok().body())).as("once").isEqualTo("20 Hearts, day 1, best 1");
		assertThat(reached(mira.get("/v1/hearts").ok().body(), "hello")).isTrue();
		assertThat(summary(kai.get("/v1/hearts").ok().body())).as("nobody earns for what a partner does")
				.isEqualTo("0 Hearts, day 0, best 0");

		// What was refused doesn't count, and neither does changing or ending a moment.
		mira.pause(pairId, true).ok();
		mira.share(pairId, "SLEEPING").refused(409, "SHARING_PAUSED");
		mira.pause(pairId, false).ok();
		mira.share(UUID.randomUUID(), "SLEEPING").refused(409, "PAIR_CHANGED");
		mira.delete("/v1/pair/status?pairId=" + pairId).ok();
		assertThat(progress(mira.get("/v1/hearts").ok().body(), "close")).isEqualTo(2);

		at("2027-03-02T00:05", INDIA);
		again(mira).share(pairId, "AWAKE").ok();
		assertThat(progress(mira.get("/v1/hearts").ok().body(), "close")).isEqualTo(3);
	}

	@Test
	void hugsAndGoodNightsReachTheirGoalsOnceAndThenStopCounting() {
		at("2027-03-01T22:00", INDIA);
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		for (var day = 1; day <= 6; day++) {
			at("2027-03-0%dT22:00".formatted(day), INDIA);
			again(mira);
			mira.send(pairId, "HUG").ok();
			mira.send(pairId, "HUG").ok();
			mira.send(pairId, "KISS").ok();
			mira.share(pairId, "SLEEPING").ok();
			var now = mira.get("/v1/hearts").ok().body();
			assertThat(progress(now, "hugs")).isEqualTo(Math.min(day, 3));
			if (day < 3) {
				collect(mira, "hugs").refused(409, "NOT_REACHED");
			} else {
				collect(mira, "hugs").ok();
			}
			assertThat(progress(now, "nights")).isEqualTo(Math.min(day, 5));
			assertThat(collect(mira, "nights").status()).isEqualTo(day < 5 ? 409 : 200);
		}
		assertThat(mira.get("/v1/hearts").ok().body().get("balance").asInt()).isEqualTo(15 + 15);
		assertThat(db.sql("select hugs * 100 + nights from wallets").query(Integer.class).single())
				.as("no more is kept than the goal needs").isEqualTo(305);
	}

	@Test
	void aHugFromTheWidgetCountsButTheWidgetCantSeeTheWallet() {
		at("2027-03-01T22:00", INDIA);
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		var widget = mira.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		call(HttpMethod.POST, "/v1/widget/gesture", widget, Map.of("pairId", pairId, "kind", "HUG"), newKey()).ok();
		call(HttpMethod.POST, "/v1/widget/gesture", widget, Map.of("pairId", pairId, "kind", "HI"), newKey()).ok();
		assertThat(progress(mira.get("/v1/hearts").ok().body(), "hugs")).isEqualTo(1);
		get("/v1/hearts", widget).refused(403, "FORBIDDEN");
		get("/v1/hearts/history", widget).refused(403, "FORBIDDEN");
		post("/v1/hearts/check-in", widget, Map.of("zone", INDIA)).refused(403, "FORBIDDEN");
		post("/v1/hearts/unlock", widget, Map.of("item", "bunny", "price", 200)).refused(403, "FORBIDDEN");
		post("/v1/hearts/collect", widget, Map.of("achievement", "hello")).refused(403, "FORBIDDEN");
		get("/v1/hearts", null).refused(401, "SESSION_EXPIRED");
	}

	@Test
	void thirtyMomentsNeedManyDaysAndEveryKindOfMomentCounts() {
		at("2027-03-01T10:00", INDIA);
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		var kinds = new String[] { "AWAKE", "BUSY", "MISSING_YOU", "GAMING", "FREE_FOR_CALL", "LOVE_YOU", "EATING", "STUDYING" };
		for (var day = 1; day <= 4; day++) {
			at("2027-03-0%dT10:00".formatted(day), INDIA);
			again(mira);
			for (var kind : kinds) {
				mira.share(pairId, kind).ok();
			}
			assertThat(progress(mira.get("/v1/hearts").ok().body(), "close")).isEqualTo(Math.min(30, day * 8));
		}
		assertThat(reached(collect(mira, "close").ok().body(), "close")).isTrue();
	}

	private Reply unlock(Person person, String item, int price) {
		return person.post("/v1/hearts/unlock", Map.of("item", item, "price", price));
	}

	private Reply wear(Person person, String avatar) {
		return person.saveCharacter(person.name, Map.of("base", "kit", "skin", "honey", "avatar", avatar));
	}

	private void gift(Person person, int hearts) {
		db.sql("insert into wallets (user_id) select id from users where email = ? on conflict do nothing").param(person.name + "@example.com").update();
		db.sql("""
				insert into heart_entries (user_id, amount, reason, about, created_at)
				select id, ?, 'ACHIEVEMENT', 'gift ' || gen_random_uuid(), now() from users where email = ?""").params(hearts, person.name + "@example.com").update();
		db.sql("update wallets set balance = balance + ? where user_id = (select id from users where email = ?)")
				.params(hearts, person.name + "@example.com").update();
	}

	private static boolean owned(JsonNode hearts, String id) {
		for (var avatar : hearts.get("avatars")) {
			if (avatar.get("id").asString().equals(id)) {
				return avatar.get("owned").asBoolean();
			}
		}
		throw new AssertionError(id);
	}

	@Test
	void unlockingTakesThePriceOnceAndTheAvatarCanBeWorn() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		gift(mira, 360);
		assertThat(owned(mira.get("/v1/hearts").ok().body(), "bunny")).isFalse();
		wear(mira, "bunny").refused(403, "NOT_UNLOCKED");
		var after = unlock(mira, "bunny", 200).ok().body();
		assertThat(after.get("balance").asInt()).isEqualTo(160);
		assertThat(owned(after, "bunny")).isTrue();
		assertThat(owned(after, "cocoa")).isFalse();
		assertThat(unlock(mira, "bunny", 200).ok().body()).as("the answer got lost, the app asks again").isEqualTo(after);
		assertThat(unlock(mira, "bunny", 999).ok().body()).as("nobody pays again for what is theirs").isEqualTo(after);
		var entry = mira.get("/v1/hearts/history").ok().body().at("/entries/0");
		assertThat(entry.get("reason").asString() + " " + entry.get("about").asString() + " " + entry.get("amount").asInt()).isEqualTo("UNLOCK bunny -200");

		var before = kai.get("/v1/pair").body().get("revision").asLong();
		assertThat(wear(mira, "bunny").ok().body().at("/look/avatar").asString()).isEqualTo("bunny");
		var seen = kai.get("/v1/pair").ok().body();
		assertThat(seen.at("/partner/look/avatar").asString()).as("the partner sees it").isEqualTo("bunny");
		assertThat(seen.get("revision").asLong()).as("and their phone hears about it").isGreaterThan(before);
		var widget = kai.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		assertThat(get("/v1/widget/snapshot", widget).ok().body().at("/partner/look/avatar").asString()).isEqualTo("bunny");

		// Seeing it is not owning it.
		wear(kai, "bunny").refused(403, "NOT_UNLOCKED");
		assertThat(owned(kai.get("/v1/hearts").ok().body(), "bunny")).isFalse();

		// Taken off, the character from before is there again, as it was.
		var off = mira.saveCharacter("mira", Map.of("base", "kit", "skin", "honey")).ok().body();
		assertThat(off.get("look").has("avatar")).isFalse();
		assertThat(off.at("/look/base").asString()).isEqualTo("kit");
		assertThat(kai.get("/v1/pair").body().at("/partner/look").has("avatar")).isFalse();

		// It stays theirs when the two separate.
		kai.delete("/v1/pair?pairId=" + pairId).ok();
		wear(mira, "bunny").ok();
	}

	@Test
	void nobodySpendsWhatTheyDontHaveOrWithoutHavingSeenThePrice() {
		var mira = person("mira");
		unlock(mira, "cocoa", 150).refused(409, "TOO_FEW_HEARTS");
		assertThat(db.sql("select count(*) from wallets").query(Integer.class).single()).as("nothing is left of the attempt").isZero();
		gift(mira, 149);
		unlock(mira, "cocoa", 150).refused(409, "TOO_FEW_HEARTS");
		unlock(mira, "cocoa", 1).refused(409, "PRICE_CHANGED");
		unlock(mira, "cocoa", -150).refused(409, "PRICE_CHANGED");
		unlock(mira, "moon", 250).refused(422, "INVALID_INPUT");
		unlock(mira, "hello", 10).refused(422, "INVALID_INPUT");
		mira.post("/v1/hearts/unlock", Map.of("item", "cocoa")).refused(422, "INVALID_INPUT");
		gift(mira, 1);
		assertThat(unlock(mira, "cocoa", 150).ok().body().get("balance").asInt()).isZero();
		unlock(mira, "bunny", 200).refused(409, "TOO_FEW_HEARTS");
		mira.saveCharacter("mira", Map.of("avatar", "moon")).refused(422, "INVALID_INPUT");
	}

	@Test
	void manyTapsAtOncePayOnceAndNeverBelowZero() throws Exception {
		var mira = person("mira");
		gift(mira, 349); // enough for either, not for both
		try (var phones = Executors.newFixedThreadPool(8)) {
			var taps = new ArrayList<Callable<Integer>>();
			for (var i = 0; i < 8; i++) {
				taps.add(() -> unlock(mira, "bunny", 200).status());
				taps.add(() -> unlock(mira, "cocoa", 150).status());
			}
			for (var answer : phones.invokeAll(taps)) {
				assertThat(answer.get()).isIn(200, 409);
			}
		}
		assertThat(db.sql("select count(*) from heart_entries where reason = 'UNLOCK'").query(Integer.class).single()).isEqualTo(1);
		assertThat(mira.get("/v1/hearts").ok().body().get("balance").asInt()).isIn(149, 199);
	}

	@Test
	void everythingToUnlockIsAnAvatarThatSomeoneCanWear() {
		var mira = person("mira");
		gift(mira, 100_000);
		for (var avatar : mira.get("/v1/hearts").ok().body().get("avatars")) {
			unlock(mira, avatar.get("id").asString(), avatar.get("price").asInt()).ok();
			wear(mira, avatar.get("id").asString()).ok();
		}
	}

	@Test
	void theWalletSurvivesSeparatingAndSigningInAgainButNotErasure() {
		at("2027-03-01T10:00", INDIA);
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		visit(mira, INDIA);
		mira.share(pairId, "AWAKE").ok();
		collect(mira, "hello").ok();
		assertThat(db.sql("select counted_kinds::text from wallets").query(String.class).single()).isEqualTo("{AWAKE}");
		kai.delete("/v1/pair?pairId=" + pairId).ok();
		assertThat(db.sql("select counted_kinds::text from wallets").query(String.class).single())
				.as("what was shared is gone at once, for both").isEqualTo("{}");
		assertThat(summary(mira.get("/v1/hearts").ok().body())).isEqualTo("20 Hearts, day 1, best 1");
		assertThat(summary(visitAt(mira, "2027-03-02T10:00", INDIA))).as("nobody needs a partner for it")
				.isEqualTo("30 Hearts, day 2, best 2");

		db.sql("delete from users where email = 'mira@example.com'").update(); // as housekeeping does after a week
		for (var table : new String[] { "wallets", "heart_entries" }) {
			assertThat(db.sql("select count(*) from " + table).query(Integer.class).single()).as(table).isZero();
		}
	}

	@Test
	void whatCountedTodayIsForgottenADayLater() {
		at("2027-03-01T10:00", INDIA);
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		mira.share(pairId, "UNWELL").ok();
		housekeeping();
		assertThat(db.sql("select counted_kinds::text from wallets").query(String.class).single()).isEqualTo("{UNWELL}");
		at("2027-03-03T10:00", INDIA);
		housekeeping();
		assertThat(db.sql("select counted_kinds::text || moments from wallets").query(String.class).single()).isEqualTo("{}1");
	}

	@Test
	void theHistoryShowsEverythingNewestFirstPageByPage() {
		at("2027-01-01T10:00", INDIA);
		var mira = person("mira");
		var pairId = pair(mira, person("kai"));
		visit(mira, INDIA);
		mira.share(pairId, "AWAKE").ok();
		collect(mira, "hello").ok();
		var page = mira.get("/v1/hearts/history").ok().body();
		assertThat(page.get("next").isNull()).isTrue();
		assertThat(page.get("entries")).hasSize(2);
		assertThat(page.at("/entries/0/reason").asString() + " " + page.at("/entries/0/about").asString()).isEqualTo("ACHIEVEMENT hello");
		assertThat(page.at("/entries/1/reason").asString() + " " + page.at("/entries/1/about").asString()).isEqualTo("VISIT 2027-01-01");
		assertThat(Instant.parse(page.at("/entries/1/at").asString())).isEqualTo(TestClock.NOW.get());

		db.sql("""
				insert into heart_entries (user_id, amount, reason, about, created_at)
				select u.id, 1, 'VISIT', 'test ' || n, now() from users u, generate_series(1, 118) n where u.email = 'mira@example.com'""")
				.update();
		db.sql("update wallets set balance = balance + 118").update();
		var seen = new ArrayList<Long>();
		var next = "";
		for (var pages = 0; pages < 3; pages++) {
			page = mira.get("/v1/hearts/history" + next).ok().body();
			page.get("entries").forEach(e -> seen.add(e.get("id").asLong()));
			next = "?before=" + page.get("next").asString();
		}
		assertThat(page.get("next").isNull()).isTrue();
		assertThat(seen).hasSize(120).doesNotHaveDuplicates().isSortedAccordingTo((a, b) -> Long.compare(b, a));
		assertThat(again(person("other")).get("/v1/hearts/history").ok().body().get("entries")).as("only one's own").isEmpty();
	}

	@Test
	void theDatabaseItselfRefusesToChangeTheBooks() {
		at("2027-03-01T10:00", INDIA);
		var mira = person("mira");
		visit(mira, INDIA);
		assertThatThrownBy(() -> db.sql("update heart_entries set amount = 1000").update()).hasMessageContaining("only ever added");
		assertThatThrownBy(() -> db.sql("update wallets set balance = -1").update()).hasMessageContaining("wallets");
		assertThatThrownBy(() -> db.sql("""
				insert into heart_entries (user_id, amount, reason, about, created_at)
				select user_id, amount, reason, about, created_at from heart_entries""").update()).hasMessageContaining("heart_entries");
	}
}
