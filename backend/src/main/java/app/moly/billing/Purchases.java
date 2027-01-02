package app.moly.billing;

import app.moly.common.ApiException;
import app.moly.common.Audit;
import app.moly.common.Sql;
import app.moly.pair.PairStore;
import java.time.Clock;
import java.time.Duration;
import java.util.Collection;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

/** Keeps our copy of what was bought like the shop's: when somebody buys, when the shop has news, and now and then. */
@Service
class Purchases {

	private static final Logger log = LoggerFactory.getLogger(Purchases.class);

	/** News can get lost, such as while the server was off. */
	private static final Duration LOOK_AGAIN = Duration.ofDays(1);

	private final Plans plans;
	private final List<Shop> shops;
	private final PairStore pairs;
	private final Audit audit;
	private final JdbcClient db;
	private final TransactionTemplate together;
	private final Clock clock;

	Purchases(Plans plans, List<Shop> shops, PairStore pairs, Audit audit, JdbcClient db, TransactionTemplate together, Clock clock) {
		this.plans = plans;
		this.shops = shops;
		this.pairs = pairs;
		this.audit = audit;
		this.db = db;
		this.together = together;
		this.clock = clock;
	}

	/** Somebody has bought something, or wants back what they bought before. */
	void show(UUID userId, String store, String receipt) {
		keep(userId, store, receipt);
		audit.record(userId, "PURCHASE_CONFIRMED");
	}

	/** The shop says that something has happened to these people. What it is, we ask. */
	void news(Collection<UUID> buyers, String store) {
		for (var userId : buyers) {
			if (db.sql("select count(*) from users where id = ?").param(userId).query(Integer.class).single() > 0) {
				keep(userId, store, null);
			}
		}
	}

	private void keep(UUID userId, String store, String receipt) {
		var answer = plans.ask(userId, store, receipt);
		together.executeWithoutResult(tx -> {
			if (plans.keep(userId, store, answer)) {
				pairs.characterChanged(userId); // an outfit may have come back, or gone, and the partner has the same plan
			}
		});
	}

	/** Once after each paid time, because it may have been renewed, and otherwise once a day. */
	// ponytail: one after another, 50 per round. Ask for several at once if there are thousands.
	@Scheduled(initialDelayString = "PT1M", fixedDelayString = "PT5M")
	public void look() {
		for (var shop : shops) {
			var now = Sql.ts(clock.instant());
			var due = db.sql("""
					select user_id from purchases where store = :store and state in ('PENDING', 'ACTIVE', 'GRACE', 'CANCELED')
					  and (told_at < :yesterday or (expires_at <= :now and told_at < expires_at))
					group by user_id order by min(told_at) limit 50""")
					.param("store", shop.name()).param("now", now).param("yesterday", Sql.ts(clock.instant().minus(LOOK_AGAIN)))
					.query(UUID.class).list();
			try {
				for (var userId : shop.knowsBuyers() ? due : List.<UUID>of()) {
					keep(userId, shop.name(), null);
				}
				for (var userId : db.sql("select id from erased_users order by erased_at limit 50").query(UUID.class).list()) {
					if (shop.forget(userId)) {
						db.sql("delete from erased_users where id = ?").param(userId).update();
					}
				}
			} catch (ApiException e) {
				log.warn("Purchases can't be checked right now: {}", e.code()); // the next round tries again
			}
		}
	}
}
