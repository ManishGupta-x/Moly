package app.moly.auth;

import app.moly.common.Audit;
import app.moly.common.Crypto;
import app.moly.common.Sql;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/** Opaque, hashed, revocable tokens. Deleting a session ends all of them at once. */
@Component
public class TokenStore {

	enum Kind {
		ACCESS(Duration.ofMinutes(30)),
		REFRESH(Duration.ofDays(60)),
		/** It can fetch the partner snapshot for the widget and send a hug or say hi, and nothing else. */
		WIDGET(Duration.ofDays(30));

		final Duration life;

		Kind(Duration life) {
			this.life = life;
		}
	}

	/** A client that lost the response to a refresh may repeat it within this time. */
	private static final Duration REFRESH_GRACE = Duration.ofSeconds(30);

	private final JdbcClient db;
	private final Crypto crypto;
	private final Audit audit;
	private final Clock clock;

	TokenStore(JdbcClient db, Crypto crypto, Audit audit, Clock clock) {
		this.db = db;
		this.crypto = crypto;
		this.audit = audit;
		this.clock = clock;
	}

	@Transactional
	public Tokens openSession(UUID userId) {
		var sessionId = UUID.randomUUID();
		db.sql("insert into sessions (id, user_id, created_at) values (?, ?, ?)")
				.params(sessionId, userId, Sql.ts(clock.instant())).update();
		audit.record(userId, "SIGNED_IN");
		return issuePair(sessionId);
	}

	/** Empty when the token is unknown, expired or replayed. A replay ends the whole session. */
	@Transactional
	public Optional<Tokens> refresh(String refreshToken) {
		var now = clock.instant();
		var row = db.sql("""
				select t.session_id, t.used_at, s.user_id from tokens t join sessions s on s.id = t.session_id
				where t.hash = ? and t.kind = 'REFRESH' and t.expires_at > ? for update""")
				.params(crypto.sha256(refreshToken), Sql.ts(now))
				.query((rs, i) -> new RefreshRow(rs.getObject("session_id", UUID.class),
						rs.getObject("user_id", UUID.class), Sql.instant(rs, "used_at")))
				.optional();
		if (row.isEmpty()) {
			return Optional.empty();
		}
		var found = row.get();
		if (found.usedAt() != null && found.usedAt().plus(REFRESH_GRACE).isBefore(now)) {
			audit.record(found.userId(), "REFRESH_TOKEN_REPLAYED");
			closeSession(found.sessionId());
			return Optional.empty();
		}
		db.sql("update tokens set used_at = coalesce(used_at, ?) where hash = ?")
				.params(Sql.ts(now), crypto.sha256(refreshToken)).update();
		return Optional.of(issuePair(found.sessionId()));
	}

	@Transactional
	public WidgetToken issueWidgetToken(UUID sessionId) {
		db.sql("delete from tokens where session_id = ? and kind = 'WIDGET'").param(sessionId).update();
		return new WidgetToken(issue(sessionId, Kind.WIDGET), clock.instant().plus(Kind.WIDGET.life));
	}

	public void closeSession(UUID sessionId) {
		db.sql("delete from sessions where id = ?").param(sessionId).update();
	}

	Optional<Found> find(String token) {
		return db.sql("""
				select t.kind, t.session_id, s.user_id
				from tokens t join sessions s on s.id = t.session_id join users u on u.id = s.user_id
				where t.hash = ? and t.kind in ('ACCESS', 'WIDGET') and t.expires_at > ? and u.erase_after is null""")
				.params(crypto.sha256(token), Sql.ts(clock.instant()))
				.query((rs, i) -> new Found(Kind.valueOf(rs.getString("kind")),
						new Caller(rs.getObject("user_id", UUID.class), rs.getObject("session_id", UUID.class))))
				.optional();
	}

	private Tokens issuePair(UUID sessionId) {
		return new Tokens(issue(sessionId, Kind.ACCESS), clock.instant().plus(Kind.ACCESS.life),
				issue(sessionId, Kind.REFRESH));
	}

	private String issue(UUID sessionId, Kind kind) {
		var token = crypto.newToken();
		db.sql("insert into tokens (hash, session_id, kind, expires_at) values (?, ?, ?, ?)")
				.params(crypto.sha256(token), sessionId, kind.name(), Sql.ts(clock.instant().plus(kind.life))).update();
		return token;
	}

	public record Tokens(String accessToken, Instant accessExpiresAt, String refreshToken) {
	}

	public record WidgetToken(String token, Instant expiresAt) {
	}

	record Found(Kind kind, Caller caller) {
	}

	private record RefreshRow(UUID sessionId, UUID userId, Instant usedAt) {
	}
}
