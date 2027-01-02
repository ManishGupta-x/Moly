package app.moly.billing;

import app.moly.billing.Catalog.Level;
import app.moly.billing.Catalog.Offer;
import app.moly.billing.Shop.Answer;
import app.moly.billing.Shop.Confirmed;
import app.moly.billing.Shop.State;
import app.moly.common.ApiException;
import app.moly.common.Sql;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Who may use what. One purchase covers its owner and whoever they are paired with right now. */
@Service
public class Plans {

	/** How long a phone may rely on a partner's plan without asking again. Their real dates stay private. */
	private static final Duration BORROWED = Duration.ofDays(3);
	/** What renews by itself goes on for this long, so that nobody loses anything until the store has said that it did. */
	private static final Duration PATIENCE = Duration.ofHours(1);

	private final JdbcClient db;
	private final Catalog catalog;
	private final List<Shop> shops;
	private final Clock clock;

	Plans(JdbcClient db, Catalog catalog, List<Shop> shops, Clock clock) {
		this.db = db;
		this.catalog = catalog;
		this.shops = shops;
		this.clock = clock;
	}

	public Level level(UUID userId) {
		return purchases(userId).stream().filter(this::unlocks).map(p -> offer(p).level()).max(Comparator.naturalOrder())
				.orElse(Level.FREE);
	}

	/** Null for everything that is free. */
	public Level neededFor(Map<String, String> look) {
		return catalog.outfits().get(look.get("outfitColor"));
	}

	PlanView view(UUID userId) {
		var all = purchases(userId);
		var billing = shops.isEmpty() ? "OFF" : shops.getFirst().name();
		var prices = shops.isEmpty() ? Map.<String, String>of() : shops.getFirst().prices();
		var best = all.stream().filter(this::unlocks)
				.max(Comparator.comparing((Purchase p) -> offer(p).level()).thenComparing(Purchase::own)
						.thenComparing(p -> p.expiresAt() == null ? Instant.MAX : p.expiresAt()));
		if (best.isPresent() && !best.get().own()) {
			var recheck = clock.instant().plus(BORROWED);
			var ends = best.get().expiresAt();
			var until = ends != null && ends.isBefore(recheck) ? ends : recheck;
			return new PlanView(offer(best.get()).level(), offer(best.get()).plan(), "PARTNER", "ACTIVE", null, until, billing, prices);
		}
		// Without access the latest own purchase explains why: still pending, over, or refunded.
		var shown = best.or(() -> all.stream().filter(Purchase::own).max(Comparator.comparing(Purchase::toldAt)));
		if (shown.isEmpty()) {
			return new PlanView(Level.FREE, "free", "NONE", "NONE", null, null, billing, prices);
		}
		var mine = shown.get();
		if (best.isEmpty()) {
			var state = mine.state().unlocks() ? State.EXPIRED : mine.state();
			return new PlanView(Level.FREE, "free", "NONE", state.name(), mine.offer(), null, billing, prices);
		}
		return new PlanView(offer(mine).level(), offer(mine).plan(), "OWN", mine.state().name(), mine.offer(), mine.expiresAt(),
				billing, prices);
	}

	/**
	 * Keeps what a shop has said about somebody. Safe to repeat, and news that arrives late changes nothing.
	 *
	 * @return whether something else is unlocked now than before
	 */
	@Transactional
	public boolean keep(UUID userId, String store, Answer answer) {
		var before = level(userId);
		var told = Sql.ts(answer.toldAt());
		for (var c : answer.purchases()) {
			var ends = c.expiresAt() == null ? null : Sql.ts(c.expiresAt());
			db.sql("""
					insert into purchases as p (id, user_id, store, reference, offer, state, expires_at, told_at, created_at)
					values (?, ?, ?, ?, ?, ?, ?, ?, ?)
					on conflict (store, reference) do update set offer = excluded.offer, state = excluded.state,
					  expires_at = excluded.expires_at, told_at = excluded.told_at
					where p.user_id = excluded.user_id and p.told_at <= excluded.told_at""")
					.params(UUID.randomUUID(), userId, store, c.reference(), c.offer(), c.state().name(), ends, told,
							Sql.ts(clock.instant())).update();
			// A receipt belongs to the first account that showed it.
			var owner = db.sql("select user_id from purchases where store = ? and reference = ?").params(store, c.reference())
					.query(UUID.class).single();
			if (!owner.equals(userId)) {
				throw refused();
			}
		}
		if (answer.all()) {
			// The rest was moved to another account, such as the new one of somebody who forgot the address of the old one.
			db.sql("""
					update purchases set state = 'REVOKED', told_at = :told where user_id = :me and store = :store and told_at < :told
					  and state in ('PENDING', 'ACTIVE', 'GRACE', 'CANCELED') and reference <> all(:known)""")
					.param("told", told).param("me", userId).param("store", store)
					.param("known", answer.purchases().stream().map(Confirmed::reference).toArray(String[]::new)).update();
		}
		return level(userId) != before;
	}

	/** Takes as long as the shop takes, so never while the database is waiting. */
	Answer ask(UUID userId, String store, String receipt) {
		var shop = shops.stream().filter(s -> s.name().equals(store)).findFirst()
				.orElseThrow(() -> new ApiException(HttpStatus.CONFLICT, "BILLING_OFF", "This shop is not open"));
		var answer = shop.ask(userId, receipt);
		if (answer.purchases().isEmpty() && !answer.all()) {
			throw refused();
		}
		return answer;
	}

	private static ApiException refused() {
		return new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "PURCHASE_REFUSED", "The purchase could not be confirmed");
	}

	private boolean unlocks(Purchase p) {
		return p.state().unlocks() && (p.expiresAt() == null || p.expiresAt().isAfter(clock.instant()));
	}

	private Offer offer(Purchase p) {
		return catalog.offers().get(p.offer());
	}

	/** Test purchases stop counting as soon as the test shop is closed. Real ones always count. */
	private List<Purchase> purchases(UUID userId) {
		var testing = shops.stream().anyMatch(s -> s.name().equals("SANDBOX"));
		return db.sql("""
				select user_id = :me as own, offer, state, told_at,
				  expires_at + case when store = 'REVENUECAT' and state in ('ACTIVE', 'GRACE') then :patience else 0 end * interval '1 second' as expires_at
				from purchases
				where (user_id = :me or user_id = (
				    select o.user_id from members m join members o on o.couple_id = m.couple_id and o.user_id <> m.user_id
				    where m.user_id = :me and m.left_at is null))
				  and (store <> 'SANDBOX' or :testing)""").param("me", userId).param("testing", testing).param("patience", PATIENCE.toSeconds())
				.query((rs, i) -> new Purchase(rs.getBoolean("own"), rs.getString("offer"), State.valueOf(rs.getString("state")),
						Sql.instant(rs, "expires_at"), Sql.instant(rs, "told_at")))
				.list().stream().filter(p -> catalog.offers().containsKey(p.offer())).toList();
	}

	private record Purchase(boolean own, String offer, State state, Instant expiresAt, Instant toldAt) {
	}

	/**
	 * @param plan      {@code free}, {@code plus}, {@code pro} or {@code lifetime}
	 * @param source    {@code OWN}, {@code PARTNER} or {@code NONE}
	 * @param state     what the store says about the own purchase, or {@code NONE}
	 * @param expiresAt until when a phone may rely on this without asking again. Null when it never ends
	 * @param billing   {@code OFF} while nothing is on sale
	 */
	record PlanView(Level level, String plan, String source, String state, String offer, Instant expiresAt, String billing,
			Map<String, String> prices) {
	}
}
