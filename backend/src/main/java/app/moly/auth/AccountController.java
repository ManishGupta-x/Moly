package app.moly.auth;

import app.moly.common.ApiException;
import app.moly.common.Audit;
import app.moly.common.Sql;
import app.moly.pair.PairService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Deleting an account needs a fresh emailed code. The person disappears at once and is erased after a week. */
@RestController
@RequestMapping("/v1/me")
class AccountController {

	/** Time to change one's mind by signing in again. */
	private static final Duration REGRET = Duration.ofDays(7);

	private final JdbcClient db;
	private final SignInCodes codes;
	private final PairService pair;
	private final Audit audit;
	private final Clock clock;

	AccountController(JdbcClient db, SignInCodes codes, PairService pair, Audit audit, Clock clock) {
		this.db = db;
		this.codes = codes;
		this.pair = pair;
		this.audit = audit;
		this.clock = clock;
	}

	/** Sends a code to the account's own address. */
	@PostMapping("/deletion-code")
	@ResponseStatus(HttpStatus.ACCEPTED)
	void requestCode(@AuthenticationPrincipal Caller caller) {
		codes.send(email(caller.userId()));
	}

	/** Ends the pairing for both people and every session. The caller's own token stops working with this answer. */
	@DeleteMapping
	@Transactional(noRollbackFor = ApiException.class) // a wrong code still counts as an attempt
	public Deletion delete(@AuthenticationPrincipal Caller caller, @Valid @RequestBody Confirmation body) {
		var me = caller.userId();
		if (!codes.check(email(me), body.code())) {
			// Not 401: the session is fine, and apps answer 401 by renewing it and trying again.
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "CODE_INVALID", "The code is wrong or has expired");
		}
		// The user row first, as in pairing, so that a confirmation can't slip in between.
		var eraseAfter = clock.instant().plus(REGRET);
		db.sql("update users set erase_after = ? where id = ?").params(Sql.ts(eraseAfter), me).update();
		db.sql("delete from invites where owner_id = :me or claimant_id = :me").param("me", me).update();
		pair.disconnect(me);
		db.sql("delete from sessions where user_id = ?").param(me).update();
		audit.record(me, "DELETION_REQUESTED");
		return new Deletion(eraseAfter);
	}

	private String email(UUID userId) {
		return db.sql("select email from users where id = ?").param(userId).query(String.class).single();
	}

	record Confirmation(@NotNull @Pattern(regexp = "\\d{6}") String code) {
	}

	record Deletion(Instant eraseAfter) {
	}
}
