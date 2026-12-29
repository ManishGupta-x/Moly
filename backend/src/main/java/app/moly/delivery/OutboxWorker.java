package app.moly.delivery;

import app.moly.common.Crypto;
import app.moly.common.Sql;
import java.time.Clock;
import java.time.Duration;
import java.util.UUID;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/** Turns committed changes into refresh hints. A hint is never proof that anything was shown. */
@Component
class OutboxWorker {

	private static final int MAX_ATTEMPTS = 6;

	private final JdbcClient db;
	private final Crypto crypto;
	private final Clock clock;
	private final PushSender sender;

	OutboxWorker(JdbcClient db, Crypto crypto, Clock clock, ObjectProvider<PushSender> sender) {
		this.db = db;
		this.crypto = crypto;
		this.clock = clock;
		this.sender = sender.getIfAvailable();
	}

	// ponytail: sends inside the transaction, 20 per tick. Claim rows first and send outside it if volume grows.
	@Scheduled(fixedDelayString = "${moly.outbox-interval:PT2S}")
	@Transactional
	public void deliverDue() {
		db.sql("""
				select id, recipient_id, revision, attempts from outbox
				where done_at is null and next_attempt_at <= ? order by id limit 20 for update skip locked""")
				.param(Sql.ts(clock.instant()))
				.query((rs, i) -> new Job(rs.getLong("id"), rs.getObject("recipient_id", UUID.class),
						rs.getLong("revision"), rs.getInt("attempts")))
				.list().forEach(this::deliver);
	}

	private void deliver(Job job) {
		if (sender == null) {
			finish(job, "PUSH_NOT_CONFIGURED");
			return;
		}
		var devices = db.sql("""
				select d.id, d.platform, d.encrypted_token from devices d join sessions s on s.id = d.session_id
				where s.user_id = ?""").param(job.recipientId())
				.query((rs, i) -> new Device(rs.getObject("id", UUID.class), rs.getString("platform"),
						rs.getBytes("encrypted_token")))
				.list();
		var retry = false;
		for (var device : devices) {
			switch (sender.send(device.platform(), crypto.decrypt(device.encryptedToken()), job.revision())) {
				case SENT -> { }
				case INVALID_TOKEN -> db.sql("delete from devices where id = ?").param(device.id()).update();
				case RETRY -> retry = true;
			}
		}
		if (!retry) {
			finish(job, devices.isEmpty() ? "NO_DEVICE" : "SENT");
		} else if (job.attempts() + 1 >= MAX_ATTEMPTS) {
			finish(job, "GAVE_UP");
		} else {
			var wait = Duration.ofSeconds(5L << job.attempts());
			db.sql("update outbox set attempts = attempts + 1, next_attempt_at = ? where id = ?")
					.params(Sql.ts(clock.instant().plus(wait)), job.id()).update();
		}
	}

	private void finish(Job job, String outcome) {
		db.sql("update outbox set done_at = ?, outcome = ? where id = ?")
				.params(Sql.ts(clock.instant()), outcome, job.id()).update();
	}

	private record Job(long id, UUID recipientId, long revision, int attempts) {
	}

	private record Device(UUID id, String platform, byte[] encryptedToken) {
	}
}
