package app.moly.delivery;

import app.moly.common.Crypto;
import app.moly.common.Sql;
import app.moly.delivery.PushSender.Address;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.EnumSet;
import java.util.HashSet;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Turns committed changes into refresh hints. A hint is never proof that anything was shown.
 *
 * <p>A hint is claimed first and sent afterwards, without a lock: otherwise the next moment of the partner would have to
 * wait for Apple. News that arrives meanwhile makes the same row due again.
 */
@Component
class OutboxWorker {

	private static final Logger log = LoggerFactory.getLogger(OutboxWorker.class);

	/** Should the server stop in the middle, the hint is due again after this. */
	private static final Duration CLAIM = Duration.ofMinutes(5);
	/** First a short hiccup, then the quarter of an hour that Apple asks for. Later the widget has asked by itself. */
	private static final List<Duration> WAITS = List.of(Duration.ofSeconds(5), Duration.ofMinutes(1), Duration.ofMinutes(15));

	private final JdbcClient db;
	private final Crypto crypto;
	private final Clock clock;
	private final List<PushSender> senders;

	OutboxWorker(JdbcClient db, Crypto crypto, Clock clock, List<PushSender> senders) {
		this.db = db;
		this.crypto = crypto;
		this.clock = clock;
		this.senders = senders;
	}

	// ponytail: one after another, 20 per round. Send several at once if volume grows.
	@Scheduled(fixedDelayString = "${moly.outbox-interval:PT2S}")
	public void deliverDue() {
		var now = clock.instant();
		var jobs = db.sql("""
				update outbox set next_attempt_at = ? where id in (
				  select id from outbox where done_at is null and next_attempt_at <= ? order by id limit 20 for update skip locked)
				returning id, recipient_id, revision, attempts, told, alert_revision, alert_until""")
				.params(Sql.ts(now.plus(CLAIM)), Sql.ts(now))
				.query((rs, i) -> new Job(rs.getLong("id"), rs.getObject("recipient_id", UUID.class), rs.getLong("revision"),
						rs.getInt("attempts"), List.of((String[]) rs.getArray("told").getArray()),
						rs.getLong("alert_revision"), Sql.instant(rs, "alert_until")))
				.list();
		for (var job : jobs) {
			try {
				deliver(job);
			} catch (RuntimeException e) {
				log.error("A hint couldn't be delivered", e); // it must not stand in the way of the others
				finish(job, "FAILED");
			}
		}
	}

	private void deliver(Job job) {
		var outcomes = EnumSet.noneOf(Outcome.class);
		var heard = new HashSet<String>();
		Instant again = null;
		for (var phone : phones(job.recipientId())) {
			if (!heard.add(phone.app().token())) {
				continue; // signed in twice on the same phone
			}
			var notice = phone.alert() == null || !job.worthNotifying(clock.instant()) ? null : tell(job, phone.alert());
			// The widget comes before the app. Once it has fetched the news, the app sees that and doesn't have it drawn again.
			var widget = phone.widget() == null ? null : tell(job, phone.widget());
			// A notification wakes Moly's own part for it, which fetches the news as well.
			var app = notice != null && notice.settled() ? notice : tell(job, phone.app());
			// The widget's own address also works after Moly was swiped away. With one, the app's is only a bonus.
			var quiet = widget == null || widget.outcome() == Outcome.GONE ? app : widget;
			for (var answer : notice == null ? List.of(quiet) : List.of(notice, quiet)) {
				outcomes.add(answer.outcome());
				if (answer.again() != null && (again == null || answer.again().isBefore(again))) {
					again = answer.again();
				}
			}
		}
		if (again == null) {
			finish(job, outcomes.isEmpty() ? "NO_DEVICE" : outcomes.iterator().next().name());
		} else {
			db.sql("update outbox set attempts = attempts + ?, next_attempt_at = ? where id = ? and revision = ?")
					.params(outcomes.contains(Outcome.FAILED) ? 1 : 0, Sql.ts(again), job.id(), job.revision()).update();
		}
	}

	private Answer tell(Job job, Line line) {
		var name = job.nameOf(line);
		if (job.told().contains(name)) {
			return new Answer(Outcome.SENT, null);
		}
		var sender = senders.stream().filter(s -> s.reaches(line.address())).findFirst();
		if (sender.isEmpty()) {
			return new Answer(Outcome.PUSH_NOT_CONFIGURED, null);
		}
		var now = clock.instant();
		var turn = line.turn(now);
		if (turn.isAfter(now)) {
			return new Answer(Outcome.WAITS, turn);
		}
		return switch (sender.get().send(line.address(), line.token(), line.kind() == Kind.ALERT ? job.alertUntil() : null)) {
			case SENT -> {
				db.sql("update devices set " + line.kind().spent + " = ? where id = ?")
						.params(Sql.ts(line.spentAfter(now)), line.device()).update();
				db.sql("update outbox set told = array_append(told, ?::text) where id = ? and revision = ?")
						.params(name, job.id(), job.revision()).update();
				yield new Answer(Outcome.SENT, null);
			}
			case INVALID_TOKEN -> {
				// Unless the phone has a new address by now.
				db.sql(line.kind().forget).params(line.device(), line.sealed()).update();
				yield new Answer(Outcome.GONE, null);
			}
			case REFUSED -> new Answer(Outcome.REFUSED, null);
			case RETRY -> job.attempts() < WAITS.size()
					? new Answer(Outcome.FAILED, now.plus(WAITS.get(job.attempts()))) : new Answer(Outcome.GAVE_UP, null);
		};
	}

	/** Newest first. */
	private List<Phone> phones(UUID userId) {
		return db.sql("""
				select d.* from devices d join sessions s on s.id = d.session_id
				where s.user_id = ? order by d.updated_at desc""").param(userId)
				.query((rs, i) -> {
					var ios = rs.getString("platform").equals("IOS");
					return new Phone(
							ios ? line(rs, Kind.APP, Address.IPHONE, "encrypted_token") : line(rs, Kind.ANDROID, Address.ANDROID, "encrypted_token"),
							line(rs, Kind.WIDGET, Address.IPHONE_WIDGET, "encrypted_widget_token"),
							rs.getBoolean("alerts")
									? line(rs, Kind.ALERT, ios ? Address.IPHONE_ALERT : Address.ANDROID_ALERT, "encrypted_token") : null);
				}).list();
	}

	private Line line(ResultSet rs, Kind kind, Address address, String column) throws SQLException {
		var sealed = rs.getBytes(column);
		return sealed == null ? null : new Line(rs.getObject("id", UUID.class), kind, address, sealed, crypto.decrypt(sealed),
				Sql.instant(rs, kind.spent));
	}

	/** Not if there is newer news: then the row is due again by itself. */
	private void finish(Job job, String outcome) {
		db.sql("update outbox set done_at = ?, outcome = ? where id = ? and revision = ?")
				.params(Sql.ts(clock.instant()), outcome, job.id(), job.revision()).update();
	}

	/** The best one comes first: it is what the row says in the end. */
	private enum Outcome {
		SENT, GAVE_UP, REFUSED, GONE, PUSH_NOT_CONFIGURED, FAILED, WAITS
	}

	/**
	 * How often an address is told: a few times at once, then one every so often, and what comes in between waits and is
	 * told together. Apple wants no more than two or three quiet pushes an hour for an app. For a widget it names no number.
	 * Google takes twenty at once for a phone and then one every three minutes, notifications included.
	 * Notifications have no such limit. Theirs is for the person who would hear ten of them in a minute.
	 */
	private enum Kind {
		APP("app_spent_until", 3, Duration.ofMinutes(20), "delete from devices where id = ? and encrypted_token = ?"),
		ANDROID("app_spent_until", 10, Duration.ofMinutes(3), "delete from devices where id = ? and encrypted_token = ?"),
		ALERT("alert_spent_until", 5, Duration.ofMinutes(1), "delete from devices where id = ? and encrypted_token = ?"),
		WIDGET("widget_spent_until", 5, Duration.ofMinutes(10),
				"update devices set encrypted_widget_token = null where id = ? and encrypted_widget_token = ?");

		final String spent;
		final int atOnce;
		final Duration every;
		final String forget;

		Kind(String spent, int atOnce, Duration every, String forget) {
			this.spent = spent;
			this.atOnce = atOnce;
			this.every = every;
			this.forget = forget;
		}
	}

	/** @param alertRevision the newest part of it that is worth a notification, until {@code alertUntil} */
	private record Job(long id, UUID recipientId, long revision, int attempts, List<String> told, long alertRevision, Instant alertUntil) {

		boolean worthNotifying(Instant now) {
			return alertUntil != null && alertUntil.isAfter(now);
		}

		/** Who knows it already. News that comes on top makes everybody hear it again, but nobody is notified twice. */
		String nameOf(Line line) {
			return line.device() + "/" + line.kind() + (line.kind() == Kind.ALERT ? "/" + alertRevision : "");
		}
	}

	/** @param again when to ask again, or null if there is nothing more to do */
	private record Answer(Outcome outcome, Instant again) {

		/** The phone has been told, or nobody is there. */
		boolean settled() {
			return outcome == Outcome.SENT || outcome == Outcome.GONE;
		}
	}

	/**
	 * @param widget only on an iPhone from iOS 26 on
	 * @param alert  only where somebody wants to see notifications
	 */
	private record Phone(Line app, Line widget, Line alert) {
	}

	private record Line(UUID device, Kind kind, Address address, byte[] sealed, String token, Instant spentUntil) {

		Instant turn(Instant now) {
			return from(now).minus(kind.every.multipliedBy(kind.atOnce - 1));
		}

		Instant spentAfter(Instant now) {
			return from(now).plus(kind.every);
		}

		private Instant from(Instant now) {
			return spentUntil == null || spentUntil.isBefore(now) ? now : spentUntil;
		}
	}
}
