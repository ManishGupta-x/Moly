package app.moly.pair;

import app.moly.MolyProperties;
import app.moly.billing.Catalog.Level;
import app.moly.billing.Plans;
import app.moly.common.ApiException;
import app.moly.common.Sql;
import app.moly.pair.Moments.InteractionKind;
import app.moly.pair.Moments.StatusKind;
import app.moly.pair.PairView.Me;
import app.moly.pair.PairView.Partner;
import app.moly.pair.PairView.Reaction;
import app.moly.pair.PairView.Status;
import app.moly.profile.Look;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.json.JsonMapper;

/** Couples and memberships. The couple is always found through the caller, never through an id they send. */
@Repository
public class PairStore {

	private final JdbcClient db;
	private final JsonMapper json;
	private final Clock clock;
	private final Plans plans;
	private final List<StatusKind> statusKinds;

	PairStore(JdbcClient db, JsonMapper json, Clock clock, Plans plans, MolyProperties properties) {
		this.db = db;
		this.json = json;
		this.clock = clock;
		this.plans = plans;
		this.statusKinds = properties.newMoments() ? List.of(StatusKind.values()) : StatusKind.FIRST;
	}

	/** What may be shared on this server right now. */
	List<StatusKind> statusKinds() {
		return statusKinds;
	}

	public boolean isPaired(UUID userId) {
		return membership(userId, false).isPresent();
	}

	@Transactional(propagation = Propagation.MANDATORY)
	public void create(UUID first, UUID second) {
		var id = UUID.randomUUID();
		db.sql("insert into couples (id, created_at) values (?, ?)").params(id, Sql.ts(clock.instant())).update();
		db.sql("insert into members (couple_id, user_id, slot) values (:c, :a, 'A'), (:c, :b, 'B')")
				.param("c", id).param("a", first).param("b", second).update();
		hint(id, first, 1, null);
		hint(id, second, 1, null);
	}

	@Transactional(propagation = Propagation.MANDATORY)
	public void characterChanged(UUID userId) {
		membership(userId, true).ifPresent(m -> touch(m, userId, "CHARACTER_CHANGED"));
	}

	/** With {@code lock}, writes for one couple run one after another. */
	Optional<Membership> membership(UUID userId, boolean lock) {
		return db.sql("""
				select c.id, m.paused, p.user_id as partner_id
				from members m join couples c on c.id = m.couple_id
				join members p on p.couple_id = m.couple_id and p.user_id <> m.user_id
				where m.user_id = ? and m.left_at is null and c.ended_at is null""" + (lock ? " for update of c" : ""))
				.param(userId)
				.query((rs, i) -> new Membership(rs.getObject("id", UUID.class), rs.getObject("partner_id", UUID.class),
						rs.getBoolean("paused")))
				.optional();
	}

	void touch(Membership m, UUID actor, String event) {
		touch(m, actor, event, null);
	}

	/**
	 * Moves the shared revision on, records the event and queues one hint for the partner.
	 *
	 * @param until how long it makes sense to notify the partner of it, or null for a quiet hint
	 */
	void touch(Membership m, UUID actor, String event, Instant until) {
		var revision = db.sql("update couples set revision = revision + 1 where id = ? returning revision")
				.param(m.coupleId()).query(Long.class).single();
		db.sql("insert into events (id, couple_id, actor_id, kind, revision, created_at) values (?, ?, ?, ?, ?, ?)")
				.params(UUID.randomUUID(), m.coupleId(), actor, event, revision, Sql.ts(clock.instant())).update();
		hint(m.coupleId(), m.partnerId(), revision, until);
	}

	/**
	 * News on top of news that is still on its way: everybody has to hear it, also who knows the first one already. Only a
	 * notification isn't shown again because of something quiet that came after it.
	 */
	private void hint(UUID coupleId, UUID recipient, long revision, Instant until) {
		db.sql("""
				insert into outbox (couple_id, recipient_id, revision, next_attempt_at, alert_revision, alert_until)
				values (?, ?, ?, ?, ?, ?)
				on conflict (couple_id, recipient_id) where done_at is null do update set revision = excluded.revision,
				  next_attempt_at = excluded.next_attempt_at, attempts = 0,
				  told = array(select name from unnest(outbox.told) name where name like '%/ALERT/%'),
				  alert_revision = coalesce(excluded.alert_revision, outbox.alert_revision),
				  alert_until = coalesce(excluded.alert_until, outbox.alert_until)""")
				.params(coupleId, recipient, revision, Sql.ts(clock.instant()), until == null ? null : revision,
						until == null ? null : Sql.ts(until)).update();
	}

	/** What was shared is gone again, so nobody is notified of it any more. */
	void forgetNotices(Membership m) {
		db.sql("update outbox set alert_until = null where couple_id = ? and recipient_id = ? and done_at is null")
				.params(m.coupleId(), m.partnerId()).update();
	}

	PairView view(UUID userId) {
		var now = clock.instant();
		var m = membership(userId, false).orElseThrow(PairStore::notPaired);
		var head = db.sql("select revision, created_at, together_since from couples where id = ?").param(m.coupleId())
				.query((rs, i) -> new Head(rs.getLong("revision"), Sql.instant(rs, "created_at"),
						rs.getObject("together_since", LocalDate.class))).single();
		var level = plans.level(userId); // the same for both, a purchase covers the couple
		var mine = person(m.coupleId(), userId, now, level);
		var theirs = person(m.coupleId(), m.partnerId(), now, level);
		var reaction = db.sql("""
				select id, kind, created_at, expires_at from interactions
				where couple_id = ? and actor_id = ? and expires_at > ? order by created_at desc limit 1""")
				.params(m.coupleId(), m.partnerId(), Sql.ts(now))
				.query((rs, i) -> new Reaction(rs.getObject("id", UUID.class), InteractionKind.valueOf(rs.getString("kind")),
						Sql.instant(rs, "created_at"), Sql.instant(rs, "expires_at")))
				.optional().orElse(null);
		return new PairView(m.coupleId(), head.revision(), now, head.createdAt(), head.togetherSince(),
				new Me(mine.nickname(), mine.look(), mine.lookRevision(), mine.status(), mine.version(), m.paused()),
				new Partner(theirs.nickname(), theirs.look(), theirs.lookRevision(), theirs.status()), reaction,
				statusKinds);
	}

	private Person person(UUID coupleId, UUID userId, Instant now, Level level) {
		return db.sql("""
				select u.nickname, c.look, c.revision, s.kind, s.title, s.sign, s.created_at, s.expires_at,
				  coalesce(s.version, 0) as version
				from users u join characters c on c.user_id = u.id
				left join current_status s on s.user_id = u.id and s.couple_id = ?
				where u.id = ?""").params(coupleId, userId)
				.query((rs, i) -> new Person(rs.getString("nickname"), within(level, json.readValue(rs.getString("look"), Look.class)),
						rs.getInt("revision"), status(rs, now), rs.getLong("version")))
				.single();
	}

	/** An outfit whose plan has ended is stored but not worn. The painted one takes its place. */
	private Look within(Level level, Look look) {
		var needed = plans.neededFor(look.choices());
		return needed == null || needed.compareTo(level) <= 0 ? look
				: look.with("outfitColor", "kit".equals(look.choices().get("base")) ? "charcoal" : "pink");
	}

	private static Status status(ResultSet rs, Instant now) throws SQLException {
		var expires = Sql.instant(rs, "expires_at");
		var kind = StatusKind.find(rs.getString("kind"));
		if (kind == null || !expires.isAfter(now)) {
			return null;
		}
		var own = kind == StatusKind.OWN;
		return new Status(kind, own ? rs.getString("title") : null, own ? rs.getString("sign") : null,
				Sql.instant(rs, "created_at"), expires, rs.getLong("version"));
	}

	static ApiException notPaired() {
		return new ApiException(HttpStatus.NOT_FOUND, "NOT_PAIRED", "You are not paired");
	}

	record Membership(UUID coupleId, UUID partnerId, boolean paused) {
	}

	private record Head(long revision, Instant createdAt, LocalDate togetherSince) {
	}

	private record Person(String nickname, Look look, int lookRevision, Status status, long version) {
	}
}
