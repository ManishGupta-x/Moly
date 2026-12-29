package app.moly.pairing;

import app.moly.common.ApiException;
import app.moly.common.Audit;
import app.moly.common.Crypto;
import app.moly.common.Sql;
import app.moly.pair.PairStore;
import app.moly.pairing.InviteController.Invite;
import app.moly.pairing.InviteController.NewInvite;
import app.moly.pairing.InviteController.Person;
import app.moly.pairing.InviteController.State;
import app.moly.profile.Look;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Stream;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.json.JsonMapper;

/**
 * Pairing needs two decisions. Lock order is always: user rows by id, then the invite. That serialises
 * concurrent confirmations, and a partial unique index on members is the last line of defence.
 */
@Service
class InviteService {

	private static final Duration LIFE = Duration.ofMinutes(15);

	private final JdbcClient db;
	private final Crypto crypto;
	private final Audit audit;
	private final PairStore pairs;
	private final JsonMapper json;
	private final Clock clock;

	InviteService(JdbcClient db, Crypto crypto, Audit audit, PairStore pairs, JsonMapper json, Clock clock) {
		this.db = db;
		this.crypto = crypto;
		this.audit = audit;
		this.pairs = pairs;
		this.json = json;
		this.clock = clock;
	}

	@Transactional
	NewInvite create(UUID userId) {
		lockUsers(userId);
		requireReady(userId);
		closeOpenInvites(userId);
		var now = clock.instant();
		var code = crypto.newInviteCode();
		var id = UUID.randomUUID();
		db.sql("insert into invites (id, owner_id, code_digest, created_at, expires_at) values (?, ?, ?, ?, ?)")
				.params(id, userId, digest(code), Sql.ts(now), Sql.ts(now.plus(LIFE))).update();
		return new NewInvite(id, code, now.plus(LIFE));
	}

	/** Unknown, used, expired and cancelled codes all look the same to the caller. */
	@Transactional
	Invite claim(UUID userId, String code) {
		lockUsers(userId);
		requireReady(userId);
		var row = db.sql("select * from invites where code_digest = ? for update").param(digest(code))
				.query(InviteService::row).optional().filter(this::open).orElseThrow(InviteService::closed);
		if (row.ownerId().equals(userId)) {
			throw new ApiException(HttpStatus.CONFLICT, "OWN_INVITE", "This is your own code");
		}
		if (row.claimantId() != null) {
			if (row.claimantId().equals(userId)) {
				return view(row, userId);
			}
			throw closed();
		}
		closeOpenInvites(userId);
		// Both people get a full window to read what they are agreeing to.
		db.sql("update invites set claimant_id = ?, expires_at = ? where id = ?")
				.params(userId, Sql.ts(clock.instant().plus(LIFE)), row.id()).update();
		return get(userId, row.id());
	}

	Optional<Invite> current(UUID userId) {
		return db.sql("""
				select * from invites where (owner_id = :me or claimant_id = :me) and closed_at is null
				and expires_at > :now order by created_at desc limit 1""")
				.param("me", userId).param("now", Sql.ts(clock.instant()))
				.query(InviteService::row).optional().map(row -> view(row, userId));
	}

	Invite get(UUID userId, UUID inviteId) {
		return view(find(userId, inviteId, ""), userId);
	}

	@Transactional
	Invite confirm(UUID userId, UUID inviteId) {
		var peek = find(userId, inviteId, "");
		if (peek.claimantId() == null) {
			throw new ApiException(HttpStatus.CONFLICT, "NOBODY_JOINED", "Nobody has used this code yet");
		}
		lockUsers(peek.ownerId(), peek.claimantId());
		var row = find(userId, inviteId, " for update");
		if (!open(row)) {
			var view = view(row, userId);
			if (view.state() == State.PAIRED) {
				return view; // a repeated confirmation after the pair was made
			}
			throw closed();
		}
		db.sql("insert into confirmations (invite_id, user_id, confirmed_at) values (?, ?, ?) on conflict do nothing")
				.params(inviteId, userId, Sql.ts(clock.instant())).update();
		if (confirmations(inviteId) == 2) {
			if (pairs.isPaired(row.ownerId()) || pairs.isPaired(row.claimantId())) {
				throw alreadyPaired();
			}
			pairs.create(row.ownerId(), row.claimantId());
			closeOpenInvites(row.ownerId());
			closeOpenInvites(row.claimantId());
			audit.record(row.ownerId(), "PAIRED");
			audit.record(row.claimantId(), "PAIRED");
		}
		return get(userId, inviteId);
	}

	@Transactional
	void close(UUID userId, UUID inviteId) {
		find(userId, inviteId, " for update");
		db.sql("update invites set closed_at = ? where id = ? and closed_at is null")
				.params(Sql.ts(clock.instant()), inviteId).update();
	}

	private void lockUsers(UUID... ids) {
		Stream.of(ids).sorted().forEach(id -> db.sql("select 1 from users where id = ? for update").param(id)
				.query(Integer.class).single());
	}

	private void requireReady(UUID userId) {
		if (pairs.isPaired(userId)) {
			throw alreadyPaired();
		}
		if (db.sql("select count(*) from characters where user_id = ?").param(userId).query(Integer.class).single() == 0) {
			throw new ApiException(HttpStatus.CONFLICT, "CHARACTER_REQUIRED", "Create your character first");
		}
	}

	private void closeOpenInvites(UUID userId) {
		db.sql("""
				update invites set closed_at = :now
				where closed_at is null and (owner_id = :me or claimant_id = :me)""")
				.param("now", Sql.ts(clock.instant())).param("me", userId).update();
	}

	private Row find(UUID userId, UUID inviteId, String lock) {
		return db.sql("select * from invites where id = :id and (owner_id = :me or claimant_id = :me)" + lock)
				.param("id", inviteId).param("me", userId).query(InviteService::row).optional()
				.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "No such invite"));
	}

	private boolean open(Row row) {
		return row.closedAt() == null && row.expiresAt().isAfter(clock.instant());
	}

	private int confirmations(UUID inviteId) {
		return db.sql("select count(*) from confirmations where invite_id = ?").param(inviteId).query(Integer.class).single();
	}

	private Invite view(Row row, UUID me) {
		var confirmed = db.sql("select count(*) from confirmations where invite_id = ? and user_id = ?")
				.params(row.id(), me).query(Integer.class).single() == 1;
		State state;
		if (confirmations(row.id()) == 2) {
			state = State.PAIRED;
		} else if (!open(row)) {
			state = State.CLOSED;
		} else {
			state = row.claimantId() == null ? State.WAITING : State.CONFIRMING;
		}
		var other = row.ownerId().equals(me) ? row.claimantId() : row.ownerId();
		// Profiles are only visible while both people are deciding or once they are paired.
		var person = other == null || state == State.CLOSED ? null : db.sql("""
				select u.nickname, c.look from users u join characters c on c.user_id = u.id where u.id = ?""").param(other)
				.query((rs, i) -> new Person(rs.getString("nickname"), json.readValue(rs.getString("look"), Look.class)))
				.optional().orElse(null);
		return new Invite(row.id(), state, row.expiresAt(), person, confirmed);
	}

	private byte[] digest(String code) {
		return crypto.keyed("invite", code.replaceAll("[\\s-]", "").toUpperCase(Locale.ROOT));
	}

	private static ApiException closed() {
		return new ApiException(HttpStatus.GONE, "INVITE_CLOSED", "This invite is closed");
	}

	private static ApiException alreadyPaired() {
		return new ApiException(HttpStatus.CONFLICT, "ALREADY_PAIRED", "Disconnect before pairing again");
	}

	private static Row row(ResultSet rs, int i) throws SQLException {
		return new Row(rs.getObject("id", UUID.class), rs.getObject("owner_id", UUID.class),
				rs.getObject("claimant_id", UUID.class), Sql.instant(rs, "expires_at"), Sql.instant(rs, "closed_at"));
	}

	private record Row(UUID id, UUID ownerId, UUID claimantId, Instant expiresAt, Instant closedAt) {
	}
}
