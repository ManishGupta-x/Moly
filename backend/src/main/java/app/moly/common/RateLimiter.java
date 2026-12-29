package app.moly.common;

import java.time.Clock;
import java.time.Duration;
import java.util.HexFormat;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/** Fixed windows in PostgreSQL, shared by all instances. Buckets are keyed digests, never raw addresses. */
@Component
public class RateLimiter {

	private final JdbcClient db;
	private final Crypto crypto;
	private final Clock clock;

	RateLimiter(JdbcClient db, Crypto crypto, Clock clock) {
		this.db = db;
		this.crypto = crypto;
		this.clock = clock;
	}

	/** Counts even when the caller's transaction later rolls back. */
	@Transactional(propagation = Propagation.REQUIRES_NEW, noRollbackFor = ApiException.class)
	public void hit(String action, Object subject, int limit, Duration window) {
		var now = clock.instant();
		var bucket = action + ":" + HexFormat.of().formatHex(crypto.keyed("rate", action + ":" + subject));
		var state = db.sql("""
				insert into rate_limits as r (bucket, hits, window_ends) values (:bucket, 1, :ends)
				on conflict (bucket) do update set
				  hits = case when r.window_ends <= :now then 1 else r.hits + 1 end,
				  window_ends = case when r.window_ends <= :now then :ends else r.window_ends end
				returning hits, window_ends""")
				.param("bucket", bucket).param("now", Sql.ts(now)).param("ends", Sql.ts(now.plus(window)))
				.query((rs, i) -> new Window(rs.getInt("hits"), Sql.instant(rs, "window_ends")))
				.single();
		if (state.hits() > limit) {
			throw ApiException.tooManyRequests(Math.max(1, Duration.between(now, state.ends()).toSeconds()));
		}
	}

	private record Window(int hits, java.time.Instant ends) {
	}
}
