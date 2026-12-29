package app.moly.auth;

import app.moly.common.ApiException;
import app.moly.common.Audit;
import app.moly.common.RateLimiter;
import app.moly.common.Sql;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** Email-code sign-in. The same two calls register a new address and sign in a known one. */
@RestController
@RequestMapping("/v1/auth")
class AuthController {

	private final JdbcClient db;
	private final SignInCodes codes;
	private final TokenStore tokens;
	private final RateLimiter limiter;
	private final Audit audit;
	private final Clock clock;

	AuthController(JdbcClient db, SignInCodes codes, TokenStore tokens, RateLimiter limiter, Audit audit, Clock clock) {
		this.db = db;
		this.codes = codes;
		this.tokens = tokens;
		this.limiter = limiter;
		this.audit = audit;
		this.clock = clock;
	}

	@PostMapping("/code")
	@ResponseStatus(HttpStatus.ACCEPTED)
	void requestCode(@Valid @RequestBody CodeRequest body, HttpServletRequest http) {
		limiter.hit("code-ip", http.getRemoteAddr(), 30, Duration.ofHours(1));
		codes.send(normalise(body.email()));
	}

	/** Also cancels a deletion that hasn't happened yet. {@code deletionCancelled} lets the app say so. */
	@PostMapping("/verify")
	SignedIn verify(@Valid @RequestBody VerifyRequest body, HttpServletRequest http) {
		var email = normalise(body.email());
		limiter.hit("verify-ip", http.getRemoteAddr(), 60, Duration.ofHours(1));
		if (!codes.check(email, body.code())) {
			throw new ApiException(HttpStatus.UNAUTHORIZED, "CODE_INVALID", "The code is wrong or has expired");
		}
		// Before the insert: if housekeeping has just erased the account, this finds nothing and a new one begins.
		var kept = db.sql("update users set erase_after = null where email = ? and erase_after is not null")
				.param(email).update() == 1;
		db.sql("insert into users (id, email, created_at) values (?, ?, ?) on conflict (email) do nothing")
				.params(UUID.randomUUID(), email, Sql.ts(clock.instant())).update();
		var userId = db.sql("select id from users where email = ?").param(email).query(UUID.class).single();
		if (kept) {
			audit.record(userId, "DELETION_CANCELLED");
		}
		var session = tokens.openSession(userId);
		return new SignedIn(session.accessToken(), session.accessExpiresAt(), session.refreshToken(), kept);
	}

	@PostMapping("/refresh")
	TokenStore.Tokens refresh(@Valid @RequestBody RefreshRequest body) {
		return tokens.refresh(body.refreshToken())
				.orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "SESSION_EXPIRED", "Sign in again"));
	}

	@PostMapping("/logout")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void logout(@AuthenticationPrincipal Caller caller) {
		tokens.closeSession(caller.sessionId());
	}

	private static String normalise(String email) {
		return email.strip().toLowerCase(Locale.ROOT);
	}

	record CodeRequest(@NotBlank @Email @Size(max = 254) String email) {
	}

	record VerifyRequest(@NotBlank @Email @Size(max = 254) String email, @NotNull @Pattern(regexp = "\\d{6}") String code) {
	}

	record SignedIn(String accessToken, Instant accessExpiresAt, String refreshToken, boolean deletionCancelled) {
	}

	record RefreshRequest(@NotBlank @Size(max = 100) String refreshToken) {
	}
}
