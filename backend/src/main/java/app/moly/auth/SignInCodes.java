package app.moly.auth;

import app.moly.MolyProperties;
import app.moly.common.ApiException;
import app.moly.common.Crypto;
import app.moly.common.RateLimiter;
import app.moly.common.Sql;
import java.security.MessageDigest;
import java.time.Clock;
import java.time.Duration;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.mail.MailException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

/** Emailed codes prove that someone can read an address. Only a keyed digest is stored. */
@Component
class SignInCodes {

	private static final Duration LIFE = Duration.ofMinutes(10);
	private static final int MAX_ATTEMPTS = 5;
	private static final Logger log = LoggerFactory.getLogger(SignInCodes.class);

	private final JdbcClient db;
	private final Crypto crypto;
	private final RateLimiter limiter;
	private final JavaMailSender mail;
	private final MolyProperties properties;
	private final Clock clock;

	SignInCodes(JdbcClient db, Crypto crypto, RateLimiter limiter, JavaMailSender mail, MolyProperties properties, Clock clock) {
		this.db = db;
		this.crypto = crypto;
		this.limiter = limiter;
		this.mail = mail;
		this.properties = properties;
		this.clock = clock;
	}

	void send(String email) {
		limiter.hit("code", email, 3, LIFE);
		var code = crypto.newSignInCode();
		db.sql("""
				insert into login_codes (email, digest, attempts, expires_at) values (?, ?, 0, ?)
				on conflict (email) do update set digest = excluded.digest, attempts = 0, expires_at = excluded.expires_at""")
				.params(email, digest(email, code), Sql.ts(clock.instant().plus(LIFE))).update();
		var message = new SimpleMailMessage();
		message.setFrom(properties.mailFrom());
		message.setTo(email);
		message.setSubject("Your Moly code");
		message.setText("Your Moly code is " + code + "\n\nIt works for 10 minutes. If you didn't ask for it, you can ignore this email.");
		try {
			mail.send(message);
		} catch (MailException e) {
			log.error("Sign-in mail could not be sent: {}", e.getClass().getSimpleName());
			throw new ApiException(HttpStatus.SERVICE_UNAVAILABLE, "MAIL_UNAVAILABLE", "The code could not be sent");
		}
	}

	/** True at most once per code. */
	boolean check(String email, String code) {
		// Counting the attempt and reading the digest is one statement, so parallel guesses can't exceed the limit.
		var stored = db.sql("""
				update login_codes set attempts = attempts + 1
				where email = ? and expires_at > ? and attempts < ? returning digest""")
				.params(email, Sql.ts(clock.instant()), MAX_ATTEMPTS).query(byte[].class).optional();
		var given = digest(email, code);
		return stored.isPresent() && MessageDigest.isEqual(stored.get(), given)
				&& db.sql("delete from login_codes where email = ? and digest = ?").params(email, given).update() == 1;
	}

	private byte[] digest(String email, String code) {
		return crypto.keyed("sign-in", email + ":" + code);
	}
}
