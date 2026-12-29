package app.moly.common;

import java.time.Clock;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

/** Security events only: who and what happened, never moments, nicknames or addresses. */
@Component
public class Audit {

	private final JdbcClient db;
	private final Clock clock;

	Audit(JdbcClient db, Clock clock) {
		this.db = db;
		this.clock = clock;
	}

	public void record(UUID userId, String action) {
		db.sql("insert into security_audit (user_id, action, created_at) values (?, ?, ?)")
				.params(userId, action, Sql.ts(clock.instant())).update();
	}
}
