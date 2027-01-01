package app.moly.hearts;

import app.moly.MolyProperties;
import app.moly.billing.Catalog;
import app.moly.common.ApiException;
import app.moly.common.Sql;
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

	private final JdbcClient db;
	private final Clock clock;
	private final Catalog.Hearts worth;
	private final boolean on;

	Hearts(JdbcClient db, Clock clock, Catalog catalog, MolyProperties properties) {
		this.db = db;
		this.clock = clock;
		this.worth = catalog.hearts();
		this.on = properties.hearts();
	}

	/** Safe to repeat: a day earns once, however often and from however many phones someone comes by. */
	@Transactional
	HeartsView checkIn(UUID userId, String zoneName) {
		requireOn();
		var wallet = lock(userId);
		var now = clock.instant();
		var zone = zone(zoneName, wallet.zone());
		var day = LocalDate.ofInstant(now, zone);
		// The date only ever moves on. So nobody gains days by moving their clock or their zone back and forth.
		if (wallet.lastDay() == null || day.isAfter(wallet.lastDay())) {
			var streak = goesOn(wallet, day, now, zone) ? wallet.streak() + 1 : 1;
			db.sql("""
					update wallets set streak = :streak, best = greatest(best, :streak), zone = :zone, last_day = :day, last_at = :now
					where user_id = :user""").param("streak", streak).param("zone", zone.getId()).param("day", day)
					.param("now", Sql.ts(now)).param("user", userId).update();
			book(userId, worth.daily(), Reason.VISIT, day.toString(), now);
			if (streak % 7 == 0) {
				book(userId, worth.weekly(), Reason.WEEK, day.toString(), now);
			}
			reward(userId, now);
		}
		return read(userId);
	}

	private static boolean goesOn(Wallet wallet, LocalDate day, Instant now, ZoneId zone) {
		return wallet.lastDay() != null && (day.equals(wallet.lastDay().plusDays(1))
				|| !zone.getId().equals(wallet.zone()) && Duration.between(wallet.lastAt(), now).compareTo(FLIGHT) < 0);
	}

	/**
	 * Safe to repeat: what someone owns is never paid again. {@code price} is the one they were shown. If it has changed since,
	 * nobody pays anything else without having seen it.
	 */
	@Transactional
	HeartsView unlock(UUID userId, String item, int price) {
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
		return read(userId);
	}

	/** What was unlocked stays someone's own, also while Hearts are switched off. */
	public boolean owns(UUID userId, String item) {
		return db.sql("select count(*) from heart_entries where user_id = ? and reason = 'UNLOCK' and about = ?")
				.params(userId, item).query(Integer.class).single() > 0;
	}

	@Transactional(readOnly = true)
	HeartsView view(UUID userId) {
		requireOn();
		return read(userId);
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
		reward(userId, now);
	}

	private int goal(String achievement) {
		return worth.achievements().get(achievement).goal();
	}

	/** Books every achievement whose goal has been reached and that wasn't booked before. */
	private void reward(UUID userId, Instant now) {
		var wallet = lock(userId);
		worth.achievements().forEach((id, achievement) -> {
			if (wallet.progress(id) >= achievement.goal()) {
				book(userId, achievement.reward(), Reason.ACHIEVEMENT, id, now);
			}
		});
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

	private HeartsView read(UUID userId) {
		var wallet = db.sql("select * from wallets where user_id = ?").param(userId).query(Hearts::wallet).optional()
				.orElse(Wallet.EMPTY);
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
		return new HeartsView(wallet.balance(), wallet.streak(), wallet.best(), visits > 1, earned, worth.daily(), worth.weekly(),
				achievements, avatars);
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
		VISIT, WEEK, ACHIEVEMENT, UNLOCK
	}

	/**
	 * @param streak      days in a row, up to the last visit
	 * @param returned    the streak began again with the last visit
	 * @param earnedToday what the last visit earned, with the bonus for a whole week
	 */
	record HeartsView(int balance, int streak, int best, boolean returned, int earnedToday, int daily, int weekly,
			List<Progress> achievements, List<Item> avatars) {
	}

	/** Something to unlock, or already unlocked. */
	record Item(String id, int price, boolean owned) {
	}

	/** @param reachedAt null while it hasn't been */
	record Progress(String id, int goal, int reward, int progress, Instant reachedAt) {
	}

	/** @param about the day for VISIT and WEEK, the id of an achievement or of what was unlocked otherwise */
	record Entry(long id, int amount, Reason reason, String about, Instant at) {
	}

	/** @param next goes back as {@code before} for the page after this one. Null on the last one */
	record HistoryView(List<Entry> entries, Long next) {
	}
}
