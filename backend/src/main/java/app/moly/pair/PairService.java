package app.moly.pair;

import app.moly.common.ApiException;
import app.moly.common.Audit;
import app.moly.common.Crypto;
import app.moly.common.Sql;
import app.moly.hearts.Hearts;
import app.moly.pair.Moments.InteractionKind;
import app.moly.pair.Moments.Own;
import app.moly.pair.Moments.StatusKind;
import app.moly.pair.PairStore.Membership;
import java.security.MessageDigest;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.UUID;
import java.util.function.Function;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class PairService {

	private static final Duration LONGEST = Duration.ofHours(24);

	private final JdbcClient db;
	private final PairStore pairs;
	private final Crypto crypto;
	private final Audit audit;
	private final Clock clock;
	private final Hearts hearts;

	PairService(JdbcClient db, PairStore pairs, Crypto crypto, Audit audit, Clock clock, Hearts hearts) {
		this.db = db;
		this.pairs = pairs;
		this.crypto = crypto;
		this.audit = audit;
		this.clock = clock;
		this.hearts = hearts;
	}

	/** {@code pairId} is what the client believes. A write meant for an earlier pairing must not land in a later one. */
	record Write(UUID userId, UUID pairId, String requestId) {
	}

	@Transactional(readOnly = true)
	PairView view(UUID userId) {
		return pairs.view(userId);
	}

	@Transactional
	/** {@code own} comes with {@link StatusKind#OWN} and with nothing else. */
	PairView setStatus(Write write, StatusKind kind, Own own, Integer minutes, Long expectedVersion) {
		if (!pairs.statusKinds().contains(kind)) {
			// The same answer as from a server that doesn't know it.
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "This moment can't be shared yet");
		}
		var named = own == null ? "" : ":" + own.sign() + ":" + own.title();
		return mutate(write, "status:" + kind + ":" + minutes + ":" + expectedVersion + named, kind.name(), m -> {
			requireSharing(m);
			requireVersion(m, write.userId(), expectedVersion);
			var now = clock.instant();
			var life = minutes == null ? kind.life : Duration.ofMinutes(minutes);
			db.sql("""
					insert into current_status as s (couple_id, user_id, kind, title, sign, created_at, expires_at, version)
					values (?, ?, ?, ?, ?, ?, ?, 1)
					on conflict (couple_id, user_id) do update set kind = excluded.kind, title = excluded.title,
					  sign = excluded.sign, created_at = excluded.created_at, expires_at = excluded.expires_at,
					  version = s.version + 1""")
					.params(m.coupleId(), write.userId(), kind.name(), own == null ? null : own.title().strip(),
							own == null ? null : own.sign(), Sql.ts(now), Sql.ts(now.plus(life))).update();
			hearts.shared(write.userId(), kind.name());
			return StatusKind.CLOSE.contains(kind) ? now.plus(life) : null;
		});
	}

	@Transactional
	PairView clearStatus(Write write, Long expectedVersion) {
		return mutate(write, expectedVersion == null ? "clear" : "clear:" + expectedVersion, "STATUS_CLEARED", m -> {
			requireVersion(m, write.userId(), expectedVersion);
			clear(m, write.userId());
			return null;
		});
	}

	/** Counts from the stored end, so a repeated request or a slow phone can't add the time twice. */
	@Transactional
	PairView changeEnd(Write write, Integer extendMinutes, Instant expiresAt, long expectedVersion) {
		return mutate(write, "end:" + extendMinutes + ":" + expiresAt + ":" + expectedVersion, "STATUS_END_CHANGED", m -> {
			requireSharing(m);
			requireVersion(m, write.userId(), expectedVersion);
			var now = clock.instant();
			var running = db.sql("""
					select created_at, expires_at from current_status
					where couple_id = ? and user_id = ? and expires_at > ?""").params(m.coupleId(), write.userId(), Sql.ts(now))
					.query((rs, i) -> new Running(Sql.instant(rs, "created_at"), Sql.instant(rs, "expires_at"))).optional()
					.orElseThrow(PairService::statusChanged);
			var end = extendMinutes == null ? expiresAt : running.expiresAt().plus(Duration.ofMinutes(extendMinutes));
			if (!end.isAfter(now)) {
				throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "END_PASSED", "That time has already passed");
			}
			if (end.isAfter(running.createdAt().plus(LONGEST))) {
				throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "LIMIT_REACHED", "A moment lasts 24 hours at most");
			}
			db.sql("update current_status set expires_at = ?, version = version + 1 where couple_id = ? and user_id = ?")
					.params(Sql.ts(end), m.coupleId(), write.userId()).update();
			return null;
		});
	}

	private record Running(Instant createdAt, Instant expiresAt) {
	}

	@Transactional
	PairView interact(Write write, InteractionKind kind, Long replyToVersion) {
		return mutate(write, "interact:" + kind + ":" + replyToVersion, kind.name(), m -> {
			requireSharing(m);
			var now = clock.instant();
			if (replyToVersion != null && db.sql("""
					select count(*) from current_status
					where couple_id = ? and user_id = ? and version = ? and expires_at > ?""")
					.params(m.coupleId(), m.partnerId(), replyToVersion, Sql.ts(now)).query(Integer.class).single() == 0) {
				throw new ApiException(HttpStatus.CONFLICT, "MOMENT_PASSED", "That moment has passed");
			}
			db.sql("insert into interactions (id, couple_id, actor_id, kind, created_at, expires_at) values (?, ?, ?, ?, ?, ?)")
					.params(UUID.randomUUID(), m.coupleId(), write.userId(), kind.name(), Sql.ts(now),
							Sql.ts(now.plus(kind.life))).update();
			if (kind == InteractionKind.HUG) {
				hearts.hugged(write.userId());
			}
			return now.plus(kind.life);
		});
	}

	/** Pausing withdraws everything currently shared. Resuming starts empty. The partner only sees a neutral character. */
	@Transactional
	PairView setPaused(Write write, boolean paused) {
		return mutate(write, "paused:" + paused, "SHARING_CHANGED", m -> {
			db.sql("update members set paused = ? where couple_id = ? and user_id = ?")
					.params(paused, m.coupleId(), write.userId()).update();
			if (paused) {
				clear(m, write.userId());
				db.sql("delete from interactions where couple_id = ? and actor_id = ?").params(m.coupleId(), write.userId()).update();
				pairs.forgetNotices(m);
			}
			return null;
		});
	}

	/** One day for both, whoever enters it. Null takes it away. It isn't a moment, so it also works while sharing is paused. */
	@Transactional
	PairView setAnniversary(Write write, LocalDate date) {
		// Where the day starts first it may already be tomorrow.
		if (date != null && (date.getYear() < 1900 || date.isAfter(LocalDate.now(clock.withZone(ZoneOffset.ofHours(14)))))) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "That day hasn't come yet, or is too long ago");
		}
		return mutate(write, "anniversary:" + date, "ANNIVERSARY_CHANGED", m -> {
			db.sql("update couples set together_since = ? where id = ?").params(date, m.coupleId()).update();
			return null;
		});
	}

	/** Needs nobody's approval and is safe to repeat. Shared content is erased at once. */
	@Transactional
	public void disconnect(UUID userId, UUID pairId) {
		var membership = pairs.membership(userId, true).filter(m -> m.coupleId().equals(pairId));
		if (membership.isEmpty()) {
			var was = db.sql("select count(*) from members where couple_id = ? and user_id = ?").params(pairId, userId)
					.query(Integer.class).single();
			if (was == 0) {
				throw PairStore.notPaired();
			}
			return;
		}
		end(membership.get(), userId);
	}

	/** Ends whatever pairing there is, for someone who deletes their account. */
	@Transactional
	public void disconnect(UUID userId) {
		pairs.membership(userId, true).ifPresent(m -> end(m, userId));
	}

	private void end(Membership m, UUID userId) {
		pairs.touch(m, userId, "ENDED");
		pairs.forgetNotices(m);
		var now = Sql.ts(clock.instant());
		db.sql("update couples set ended_at = ?, together_since = null where id = ?").params(now, m.coupleId()).update();
		db.sql("update members set left_at = ? where couple_id = ?").params(now, m.coupleId()).update();
		for (var table : new String[] { "current_status", "interactions", "events" }) {
			db.sql("delete from " + table + " where couple_id = ?").param(m.coupleId()).update();
		}
		hearts.separated(m.coupleId());
		audit.record(userId, "DISCONNECTED");
	}

	/**
	 * Runs {@code action} once per request id and always answers with the current, re-authorised view.
	 *
	 * @param action says until when the partner may be notified of it, or null if it is only for the widget
	 */
	private PairView mutate(Write write, String body, String event, Function<Membership, Instant> action) {
		var m = pairs.membership(write.userId(), true).orElseThrow(PairStore::notPaired);
		if (!m.coupleId().equals(write.pairId())) {
			throw new ApiException(HttpStatus.CONFLICT, "PAIR_CHANGED", "This belongs to an earlier pairing");
		}
		if (firstTime(write, body)) {
			pairs.touch(m, write.userId(), event, action.apply(m));
		}
		return pairs.view(write.userId());
	}

	private boolean firstTime(Write write, String body) {
		var digest = crypto.sha256(write.pairId() + ":" + body);
		var inserted = db.sql("""
				insert into requests (user_id, request_id, digest, created_at) values (?, ?, ?, ?) on conflict do nothing""")
				.params(write.userId(), write.requestId(), digest, Sql.ts(clock.instant())).update();
		if (inserted == 1) {
			return true;
		}
		var before = db.sql("select digest from requests where user_id = ? and request_id = ?")
				.params(write.userId(), write.requestId()).query(byte[].class).single();
		if (!MessageDigest.isEqual(before, digest)) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "REQUEST_ID_REUSED",
					"This Idempotency-Key was used for a different request");
		}
		return false;
	}

	private void clear(Membership m, UUID userId) {
		db.sql("""
				update current_status set kind = null, title = null, sign = null, created_at = null, expires_at = null,
				  version = version + 1
				where couple_id = ? and user_id = ? and kind is not null""").params(m.coupleId(), userId).update();
	}

	private static void requireSharing(Membership m) {
		if (m.paused()) {
			throw new ApiException(HttpStatus.CONFLICT, "SHARING_PAUSED", "Resume sharing first");
		}
	}

	private void requireVersion(Membership m, UUID userId, Long expected) {
		if (expected == null) {
			return;
		}
		var current = db.sql("select version from current_status where couple_id = ? and user_id = ?")
				.params(m.coupleId(), userId).query(Long.class).optional().orElse(0L);
		if (!current.equals(expected)) {
			throw statusChanged();
		}
	}

	private static ApiException statusChanged() {
		return new ApiException(HttpStatus.CONFLICT, "STATUS_CHANGED", "Your status changed on another device");
	}
}
