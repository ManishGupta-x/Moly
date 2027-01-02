package app.moly.common;

import java.time.Clock;
import java.time.Duration;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.Map;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Retention. Reads already ignore expired rows, so this only controls how long they physically remain. */
@Component
class Housekeeping {

	private static final Map<String, Duration> KEEP = Map.ofEntries(
			Map.entry("login_codes where expires_at", Duration.ZERO),
			Map.entry("tokens where expires_at", Duration.ZERO),
			Map.entry("rate_limits where window_ends", Duration.ZERO),
			Map.entry("interactions where expires_at", Duration.ZERO),
			Map.entry("events where created_at", Duration.ofHours(24)),
			Map.entry("requests where created_at", Duration.ofHours(48)),
			Map.entry("invites where expires_at", Duration.ofHours(24)),
			Map.entry("ad_watches where created_at", Duration.ofHours(48)),
			Map.entry("outbox where done_at", Duration.ofHours(24)),
			Map.entry("erased_users where erased_at", Duration.ofDays(29)), // by then everybody has been told
			Map.entry("security_audit where created_at", Duration.ofDays(30)));

	private final JdbcClient db;
	private final Clock clock;

	Housekeeping(JdbcClient db, Clock clock) {
		this.db = db;
		this.clock = clock;
	}

	@Scheduled(initialDelayString = "PT1M", fixedDelayString = "PT15M")
	public void purge() {
		var now = clock.instant();
		// Everything personal hangs on this row and goes with it. Who sold them something has to forget them as well.
		db.sql("""
				with gone as (delete from users where erase_after < :now returning id)
				insert into erased_users (id, erased_at) select id, :now from gone""").param("now", Sql.ts(now)).update();
		KEEP.forEach((target, keep) -> db.sql("delete from " + target + " < ?").param(Sql.ts(now.minus(keep))).update());
		db.sql("""
				update current_status set kind = null, title = null, sign = null, created_at = null, expires_at = null,
				  version = version + 1
				where expires_at < ?""").param(Sql.ts(now)).update();
		// Which kinds of moments counted on a day only matters until that day is over, wherever it is.
		db.sql("update wallets set counted_kinds = '{}' where counted_day < ? and counted_kinds <> '{}'")
				.param(LocalDate.ofInstant(now, ZoneOffset.UTC).minusDays(1)).update();
		// A session whose tokens have all expired can never be used again.
		db.sql("delete from sessions s where created_at < ? and not exists (select 1 from tokens t where t.session_id = s.id)")
				.param(Sql.ts(now.minus(Duration.ofDays(1)))).update();
	}
}
