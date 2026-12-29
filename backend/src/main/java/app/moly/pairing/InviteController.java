package app.moly.pairing;

import app.moly.auth.Caller;
import app.moly.common.RateLimiter;
import app.moly.profile.Look;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/v1/invites")
class InviteController {

	private final InviteService invites;
	private final RateLimiter limiter;

	InviteController(InviteService invites, RateLimiter limiter) {
		this.invites = invites;
		this.limiter = limiter;
	}

	/** Replaces any open invite. The code is returned once and only its digest is kept. */
	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	NewInvite create(@AuthenticationPrincipal Caller caller) {
		limiter.hit("invite", caller.userId(), 20, Duration.ofHours(1));
		return invites.create(caller.userId());
	}

	@PostMapping("/claim")
	Invite claim(@AuthenticationPrincipal Caller caller, @Valid @RequestBody Claim body, HttpServletRequest http) {
		limiter.hit("claim", caller.userId(), 10, Duration.ofMinutes(10));
		limiter.hit("claim-ip", http.getRemoteAddr(), 60, Duration.ofMinutes(10));
		return invites.claim(caller.userId(), body.code());
	}

	/** The open invite this person created or claimed, so pairing survives an app restart. 204 when there is none. */
	@GetMapping("/current")
	ResponseEntity<Invite> current(@AuthenticationPrincipal Caller caller) {
		return invites.current(caller.userId()).map(ResponseEntity::ok).orElse(ResponseEntity.noContent().build());
	}

	@GetMapping("/{id}")
	Invite get(@AuthenticationPrincipal Caller caller, @PathVariable UUID id) {
		return invites.get(caller.userId(), id);
	}

	@PostMapping("/{id}/confirm")
	Invite confirm(@AuthenticationPrincipal Caller caller, @PathVariable UUID id, @Valid @RequestBody Consent body) {
		return invites.confirm(caller.userId(), id);
	}

	/** Cancels (inviter) or declines (invitee). */
	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void close(@AuthenticationPrincipal Caller caller, @PathVariable UUID id) {
		invites.close(caller.userId(), id);
	}

	record Claim(@NotBlank @Size(max = 20) String code) {
	}

	record Consent(@AssertTrue(message = "must be given explicitly") boolean consent) {
	}

	record NewInvite(UUID inviteId, String code, Instant expiresAt) {
	}

	enum State {
		/** Nobody has used the code yet. */
		WAITING,
		/** Both people are known and at least one still has to confirm. */
		CONFIRMING,
		/** Both confirmed. The pair exists. */
		PAIRED,
		/** Cancelled, declined or expired. */
		CLOSED
	}

	record Invite(UUID inviteId, State state, Instant expiresAt, Person partner, boolean youConfirmed) {
	}

	record Person(String nickname, Look look) {
	}
}
