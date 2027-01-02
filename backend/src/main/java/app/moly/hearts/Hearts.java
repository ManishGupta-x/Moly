package app.moly.hearts;

import app.moly.MolyProperties;
import app.moly.billing.Catalog;
import app.moly.common.ApiException;
import app.moly.common.Sql;
import com.fasterxml.jackson.annotation.JsonIgnore;
import java.sql.Array;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Clock;
import java.time.DateTimeException;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * The wallet: what people earn by coming by and for achievements, and what they unlock with it. Day, amount and balance are decided here and never by an
 * app. How much something is worth stands in contracts/catalog.json.
 */
@Service
public class Hearts {

	/** Someone who flies may miss a day on the calendar without having stayed away for one. */
	private static final Duration FLIGHT = Duration.ofHours(36);
	private static final int PAGE = 50;
	/** An ad that was announced and not watched by then doesn't count any more. */
	private static final Duration OPEN = Duration.ofHours(1);

	private final JdbcClient db;
	private final Clock clock;
	private final Catalog.Hearts worth;
	private final boolean on;
	private final boolean ads;

	Hearts(JdbcClient db, Clock clock, Catalog catalog, MolyProperties properties, AdProperties ads) {
		this.db = db;
		this.clock = clock;
		this.worth = catalog.hearts();
		this.on = properties.hearts();
		this.ads = ads.on();
	}

	/** Collects what the day has for someone. Safe to repeat: a day earns once, from however many phones. */
	@Transactional
	HeartsView checkIn(UUID userId, String zoneName) {
		requireOn();
		var wallet = lock(userId);
		var now = clock.instant();
		var zone = zone(zoneName, wallet.zone());
		var next = next(wallet, now, zone);
		if (next != null) {
			db.sql("""
					update wallets set streak = :streak, best = greatest(best, :streak), zone = :zone, last_day = :day, last_at = :now
					where user_id = :user""").param("streak", next.day()).param("zone", zone.getId()).param("day", next.date())
					.param("now", Sql.ts(now)).param("user", userId).update();
			book(userId, worth.daily(), Reason.VISIT, next.date().toString(), now);
			if (next.hearts() > worth.daily()) {
				book(userId, worth.weekly(), Reason.WEEK, next.date().toString(), now);
			}
		}
		return read(userId, zoneName);
	}

	/**
	 * What collecting would bring right now, or null if the day has already been collected. The date only ever moves on. So
	 * nobody gains days by moving their clock or their zone back and forth.
	 */
	private Waiting next(Wallet wallet, Instant now, ZoneId zone) {
		var date = LocalDate.ofInstant(now, zone);
		if (wallet.lastDay() != null && !date.isAfter(wallet.lastDay())) {
			return null;
		}
		var goesOn = wallet.lastDay() != null && (date.equals(wallet.lastDay().plusDays(1))
				|| !zone.getId().equals(wallet.zone()) && Duration.between(wallet.lastAt(), now).compareTo(FLIGHT) < 0);
		var day = goesOn ? wallet.streak() + 1 : 1;
		return new Waiting(date, day, worth.daily() + (day % 7 == 0 ? worth.weekly() : 0));
	}

	/** Collects an achievement whose goal has been reached. Safe to repeat. */
	@Transactional
	HeartsView collect(UUID userId, String id, String zoneName) {
		requireOn();
		var achievement = worth.achievements().get(id);
		if (achievement == null) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "There is no such achievement");
		}
		if (lock(userId).progress(id) < achievement.goal()) {
			throw new ApiException(HttpStatus.CONFLICT, "NOT_REACHED", "This hasn't been reached yet");
		}
		book(userId, achievement.reward(), Reason.ACHIEVEMENT, id, clock.instant());
		return read(userId, zoneName);
	}

	/**
	 * Safe to repeat: what someone owns is never paid again. {@code price} is the one they were shown. If it has changed since,
	 * nobody pays anything else without having seen it.
	 */
	@Transactional
	HeartsView unlock(UUID userId, String item, int price, String zoneName) {
		requireOn();
		var asked = worth.avatars().get(item);
		if (asked == null) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "This can't be unlocked");
		}
		var wallet = lock(userId);
		if (!owns(userId, item)) {
			if (asked != price) {
				throw new ApiException(HttpStatus.CONFLICT, "PRICE_CHANGED", "The price has changed");
			}
			if (wallet.balance() < price) {
				throw new ApiException(HttpStatus.CONFLICT, "TOO_FEW_HEARTS", "There are not enough Hearts");
			}
			book(userId, -price, Reason.UNLOCK, item, clock.instant());
		}
		return read(userId, zoneName);
	}

	/**
	 * Somebody wants to watch an ad. The answer goes to Google with it and comes back signed, see {@link AdController}. It
	 * says nothing about the person. Until it is watched there is only ever one, so nobody can collect them.
	 */
	@Transactional
	AdWatch announce(UUID userId) {
		requireOn();
		if (!ads) {
			throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "There are no ads on this server");
		}
		var now = clock.instant();
		var ad = ad(userId, lock(userId), now);
		if (ad.left() == 0 || ad.next() != null) {
			throw new ApiException(HttpStatus.CONFLICT, "AD_TOO_SOON", "The next ad has to wait");
		}
		var open = db.sql("select id from ad_watches where user_id = ? and booked_at is null and created_at > ? order by created_at desc limit 1")
				.params(userId, Sql.ts(now.minus(OPEN.dividedBy(2)))).query(UUID.class).optional();
		if (open.isPresent()) {
			return new AdWatch(open.get());
		}
		var id = UUID.randomUUID();
		db.sql("insert into ad_watches (id, user_id, created_at) values (?, ?, ?)").params(id, userId, Sql.ts(now)).update();
		return new AdWatch(id);
	}

	/** Google has confirmed it. Safe to repeat, because Google does. */
	@Transactional
	void watched(UUID watch) {
		var userId = db.sql("select user_id from ad_watches where id = ?").param(watch).query(UUID.class).optional();
		if (!on || userId.isEmpty()) {
			return; // the account may be gone by now
		}
		lock(userId.get());
		var now = clock.instant();
		var counts = db.sql("update ad_watches set booked_at = ? where id = ? and booked_at is null and created_at > ?")
				.params(Sql.ts(now), watch, Sql.ts(now.minus(OPEN))).update();
		if (counts == 1) {
			book(userId.get(), worth.ad().reward(), Reason.AD, watch.toString(), now);
		}
	}

	private Ad ad(UUID userId, Wallet wallet, Instant now) {
		var zone = ZoneId.of(wallet.zone());
		var midnight = LocalDate.ofInstant(now, zone).atStartOfDay(zone).toInstant();
		var today = db.sql("select count(*) from ad_watches where user_id = ? and booked_at >= ?").params(userId, Sql.ts(midnight))
				.query(Integer.class).single();
		var last = db.sql("select booked_at from ad_watches where user_id = ? and booked_at is not null order by booked_at desc limit 1")
				.param(userId).query((rs, i) -> Sql.instant(rs, "booked_at")).optional();
		var next = last.map(at -> at.plus(Duration.ofMinutes(worth.ad().pauseMinutes()))).filter(now::isBefore).orElse(null);
		return new Ad(worth.ad().reward(), worth.ad().pauseMinutes(), worth.ad().perDay(), Math.max(0, worth.ad().perDay() - today), next);
	}

	/** What was unlocked stays someone's own, also while Hearts are switched off. */
	public boolean owns(UUID userId, String item) {
		return db.sql("select count(*) from heart_entries where user_id = ? and reason = 'UNLOCK' and about = ?")
				.params(userId, item).query(Integer.class).single() > 0;
	}

	/** @param zoneName where the phone is. Without it, where the last day was collected */
	@Transactional(readOnly = true)
	HeartsView view(UUID userId, String zoneName) {
		requireOn();
		return read(userId, zoneName);
	}

	/** The newest first. {@code before} is the {@code next} of the page before this one. */
	@Transactional(readOnly = true)
	HistoryView history(UUID userId, Long before) {
		requireOn();
		var found = db.sql("""
				select id, amount, reason, about, created_at from heart_entries
				where user_id = ? and id < ? order by id desc limit ?""")
				.params(userId, before == null ? Long.MAX_VALUE : before, PAGE + 1)
				.query((rs, i) -> new Entry(rs.getLong("id"), rs.getInt("amount"), Reason.valueOf(rs.getString("reason")),
						rs.getString("about"), Sql.instant(rs, "created_at"))).list();
		var more = found.size() > PAGE;
		var page = more ? found.subList(0, PAGE) : found;
		return new HistoryView(page, more ? page.getLast().id() : null);
	}

	/**
	 * Somebody shared a moment with their partner. Belongs to the same transaction, so what fails or is repeated doesn't
	 * count. Nothing is kept about it but a number, and until the next day
	 * its kind.
	 */
	@Transactional(propagation = Propagation.MANDATORY)
	public void shared(UUID userId, String kind) {
		count(userId, kind, "moments", "close", "SLEEPING".equals(kind));
	}

	/** Somebody sent their partner a hug, from the app or from a widget. */
	@Transactional(propagation = Propagation.MANDATORY)
	public void hugged(UUID userId) {
		count(userId, "HUG", "hugs", "hugs", false);
	}

	/** Two people separated. What they shared is erased at once, and so is what had counted today. The numbers stay. */
	@Transactional(propagation = Propagation.MANDATORY)
	public void separated(UUID coupleId) {
		db.sql("update wallets set counted_kinds = '{}' where user_id in (select user_id from members where couple_id = ?)")
				.param(coupleId).update();
	}

	/** A kind counts once a day, so that nobody is rewarded for flooding their partner. */
	private void count(UUID userId, String kind, String column, String achievement, boolean night) {
		if (!on) {
			return;
		}
		var wallet = lock(userId);
		var now = clock.instant();
		var day = LocalDate.ofInstant(now, ZoneId.of(wallet.zone()));
		var today = day.equals(wallet.countedDay());
		if (today && wallet.countedKinds().contains(kind)) {
			return;
		}
		db.sql("""
				update wallets set %1$s = least(%1$s + 1, :goal), nights = least(nights + :night, :nights), counted_day = :day,
				  counted_kinds = case when :today then counted_kinds || cast(:kind as text) else array[cast(:kind as text)] end
				where user_id = :user""".formatted(column)).param("goal", goal(achievement)).param("night", night ? 1 : 0)
				.param("nights", goal("nights")).param("day", day).param("today", today).param("kind", kind).param("user", userId)
				.update();
	}

	private int goal(String achievement) {
		return worth.achievements().get(achievement).goal();
	}

	/** The entry and the balance, or neither. The database refuses a second entry for the same thing. */
	private void book(UUID userId, int amount, Reason reason, String about, Instant now) {
		var booked = db.sql("""
				insert into heart_entries (user_id, amount, reason, about, created_at) values (?, ?, ?, ?, ?)
				on conflict (user_id, reason, about) do nothing""").params(userId, amount, reason.name(), about, Sql.ts(now))
				.update();
		if (booked == 1) {
			db.sql("update wallets set balance = balance + ? where user_id = ?").params(amount, userId).update();
		}
	}

	private HeartsView read(UUID userId, String zoneName) {
		var wallet = db.sql("select * from wallets where user_id = ?").param(userId).query(Hearts::wallet).optional()
				.orElse(Wallet.EMPTY);
		var waiting = next(wallet, clock.instant(), zoneName == null ? ZoneId.of(wallet.zone()) : zone(zoneName, wallet.zone()));
		var streak = waiting != null && waiting.day() == 1 ? 0 : wallet.streak();
		var earned = wallet.lastDay() == null ? 0 : db.sql("""
				select coalesce(sum(amount), 0) from heart_entries where user_id = ? and reason in ('VISIT', 'WEEK') and about = ?""")
				.params(userId, wallet.lastDay().toString()).query(Integer.class).single();
		var visits = wallet.streak() != 1 ? 0 : db.sql("""
				select count(*) from (select 1 from heart_entries where user_id = ? and reason = 'VISIT' limit 2)""")
				.param(userId).query(Integer.class).single();
		var reached = db.sql("select id, amount, reason, about, created_at from heart_entries where user_id = ? and reason = 'ACHIEVEMENT'")
				.param(userId).query((rs, i) -> new Reached(rs.getString("about"), Sql.instant(rs, "created_at"))).list();
		var owned = db.sql("select about from heart_entries where user_id = ? and reason = 'UNLOCK'").param(userId).query(String.class).set();
		var avatars = worth.avatars().entrySet().stream().map(e -> new Item(e.getKey(), e.getValue(), owned.contains(e.getKey()))).toList();
		var achievements = worth.achievements().entrySet().stream().map(e -> new Progress(e.getKey(), e.getValue().goal(),
				e.getValue().reward(), Math.min(wallet.progress(e.getKey()), e.getValue().goal()),
				reached.stream().filter(r -> r.id().equals(e.getKey())).map(Reached::at).findFirst().orElse(null))).toList();
		return new HeartsView(wallet.balance(), streak, wallet.best(), streak == 1 && visits > 1, waiting, earned, worth.daily(), worth.weekly(),
				achievements, avatars, ads ? ad(userId, wallet, clock.instant()) : null);
	}

	/** Writes for one person run one after another. The row appears with the first one. */
	private Wallet lock(UUID userId) {
		db.sql("insert into wallets (user_id) values (?) on conflict do nothing").param(userId).update();
		return db.sql("select * from wallets where user_id = ? for update").param(userId).query(Hearts::wallet).single();
	}

	private static Wallet wallet(ResultSet rs, int row) throws SQLException {
		return new Wallet(rs.getInt("balance"), rs.getInt("streak"), rs.getInt("best"), rs.getString("zone"),
				rs.getObject("last_day", LocalDate.class), Sql.instant(rs, "last_at"), rs.getInt("moments"), rs.getInt("nights"),
				rs.getInt("hugs"), rs.getObject("counted_day", LocalDate.class), kinds(rs.getArray("counted_kinds")));
	}

	private static Set<String> kinds(Array array) throws SQLException {
		return Set.copyOf(List.of((String[]) array.getArray()));
	}

	/** A phone may know a zone that this server doesn't. Then the one from before stays. */
	private static ZoneId zone(String name, String before) {
		try {
			return ZoneId.of(name);
		} catch (DateTimeException e) {
			return ZoneId.of(before);
		}
	}

	/** The same answer as from a server that doesn't know Hearts at all. */
	private void requireOn() {
		if (!on) {
			throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "There are no Hearts on this server");
		}
	}

	private record Reached(String id, Instant at) {
	}

	private record Wallet(int balance, int streak, int best, String zone, LocalDate lastDay, Instant lastAt, int moments,
			int nights, int hugs, LocalDate countedDay, Set<String> countedKinds) {

		static final Wallet EMPTY = new Wallet(0, 0, 0, "UTC", null, null, 0, 0, 0, null, Set.of());

		int progress(String achievement) {
			return switch (achievement) {
				case "hello", "close" -> moments;
				case "hugs" -> hugs;
				case "nights" -> nights;
				case "week" -> best;
				default -> 0;
			};
		}
	}

	enum Reason {
		VISIT, WEEK, ACHIEVEMENT, UNLOCK, AD
	}

	/**
	 * @param streak      days in a row, up to the last one that was collected. 0 once a day was missed
	 * @param returned    the streak began again with the last day
	 * @param waiting     what today has to collect. Null once it is collected
	 * @param earnedToday what the last day earned, with the bonus for a whole week
	 * @param ad          null where there are none
	 */
	record HeartsView(int balance, int streak, int best, boolean returned, Waiting waiting, int earnedToday, int daily, int weekly,
			List<Progress> achievements, List<Item> avatars, Ad ad) {
	}

	/**
	 * @param left how many more there are today
	 * @param next when the pause after the last one is over. Null if it is
	 */
	record Ad(int reward, int pauseMinutes, int perDay, int left, Instant next) {
	}

	record AdWatch(UUID id) {
	}

	/**
	 * @param day    which one in a row it will be
	 * @param hearts what it brings, with the bonus for a whole week
	 */
	record Waiting(@JsonIgnore LocalDate date, int day, int hearts) {
	}

	/** Something to unlock, or already unlocked. */
	record Item(String id, int price, boolean owned) {
	}

	/** @param reachedAt when it was collected. Null before, also while it waits with its goal reached */
	record Progress(String id, int goal, int reward, int progress, Instant reachedAt) {
	}

	/** @param about the day for VISIT and WEEK, the id of an achievement, of what was unlocked, or of an ad otherwise */
	record Entry(long id, int amount, Reason reason, String about, Instant at) {
	}

	/** @param next goes back as {@code before} for the page after this one. Null on the last one */
	record HistoryView(List<Entry> entries, Long next) {
	}
}
