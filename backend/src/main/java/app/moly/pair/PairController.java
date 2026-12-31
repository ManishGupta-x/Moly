package app.moly.pair;

import app.moly.auth.Caller;
import app.moly.common.ApiException;
import app.moly.common.RateLimiter;
import app.moly.pair.Moments.InteractionKind;
import app.moly.pair.Moments.Own;
import app.moly.pair.Moments.StatusKind;
import app.moly.pair.PairService.Write;
import app.moly.pair.PairView.WidgetSnapshot;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/v1")
class PairController {

	private static final String KEY = "Idempotency-Key";

	private final PairService pair;
	private final RateLimiter limiter;

	PairController(PairService pair, RateLimiter limiter) {
		this.pair = pair;
		this.limiter = limiter;
	}

	@GetMapping("/pair")
	PairView view(@AuthenticationPrincipal Caller caller) {
		return pair.view(caller.userId());
	}

	/** Together with {@link #fromWidget} the only calls a widget token may make. */
	@GetMapping("/widget/snapshot")
	WidgetSnapshot snapshot(@AuthenticationPrincipal Caller caller) {
		return WidgetSnapshot.of(pair.view(caller.userId()));
	}

	/** The button on a widget. The same gestures as from the app, but only these two, and nothing else can be sent from there. */
	@PostMapping("/widget/gesture")
	WidgetSnapshot fromWidget(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key,
			@Valid @RequestBody WidgetGesture body) {
		if (body.kind() != InteractionKind.HUG && body.kind() != InteractionKind.HI) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "A widget can only send a hug or say hi");
		}
		return WidgetSnapshot.of(pair.interact(write(caller, body.pairId(), key), body.kind(), null));
	}

	@PutMapping("/pair/status")
	PairView setStatus(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @Valid @RequestBody SetStatus body) {
		var own = body.title() == null && body.sign() == null ? null : new Own(body.title(), body.sign());
		// Only a moment of one's own has a name and a sign, and it always has both.
		if (body.kind() == StatusKind.OWN ? own == null || !own.valid() : own != null) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "title and sign belong to OWN");
		}
		return pair.setStatus(write(caller, body.pairId(), key), body.kind(), own, body.durationMinutes(), body.expectedVersion());
	}

	@DeleteMapping("/pair/status")
	PairView clearStatus(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @RequestParam UUID pairId,
			@RequestParam(required = false) Long expectedVersion) {
		return pair.clearStatus(write(caller, pairId, key), expectedVersion);
	}

	/** Moves the end of a running moment. When it was shared stays the same. */
	@PatchMapping("/pair/status")
	PairView changeEnd(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @Valid @RequestBody ChangeEnd body) {
		if ((body.extendMinutes() == null) == (body.expiresAt() == null)) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "Send either extendMinutes or expiresAt");
		}
		return pair.changeEnd(write(caller, body.pairId(), key), body.extendMinutes(), body.expiresAt(), body.expectedVersion());
	}

	@PostMapping("/pair/interactions")
	PairView interact(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @Valid @RequestBody Interact body) {
		return pair.interact(write(caller, body.pairId(), key), body.kind(), body.replyToVersion());
	}

	@PutMapping("/pair/sharing")
	PairView setSharing(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @Valid @RequestBody Sharing body) {
		return pair.setPaused(write(caller, body.pairId(), key), body.paused());
	}

	/** Without a date it takes the day away. */
	@PutMapping("/pair/anniversary")
	PairView setAnniversary(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key,
			@Valid @RequestBody Anniversary body) {
		return pair.setAnniversary(write(caller, body.pairId(), key), body.date());
	}

	@DeleteMapping("/pair")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void disconnect(@AuthenticationPrincipal Caller caller, @RequestParam UUID pairId) {
		pair.disconnect(caller.userId(), pairId);
	}

	private Write write(Caller caller, UUID pairId, String key) {
		limiter.hit("write", caller.userId(), 60, Duration.ofMinutes(1));
		if (!key.matches("[A-Za-z0-9-]{16,64}")) {
			throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT",
					KEY + " must be 16 to 64 letters, digits or dashes");
		}
		return new Write(caller.userId(), pairId, key);
	}

	record SetStatus(@NotNull UUID pairId, @NotNull StatusKind kind,
			@Size(max = 20) @Pattern(regexp = "[^\\p{Cntrl}]*", message = "contains control characters") String title,
			@Size(max = 32) String sign, @Min(5) @Max(1440) Integer durationMinutes, Long expectedVersion) {
	}

	/** Exactly one of {@code extendMinutes} (counted from the current end) and {@code expiresAt}. */
	record ChangeEnd(@NotNull UUID pairId, @NotNull Long expectedVersion, @Min(1) @Max(1440) Integer extendMinutes,
			Instant expiresAt) {
	}

	/** {@code replyToVersion} ties the gesture to the partner status being answered. It is refused once that has passed. */
	record Interact(@NotNull UUID pairId, @NotNull InteractionKind kind, Long replyToVersion) {
	}

	record WidgetGesture(@NotNull UUID pairId, @NotNull InteractionKind kind) {
	}

	record Sharing(@NotNull UUID pairId, @NotNull Boolean paused) {
	}

	record Anniversary(@NotNull UUID pairId, LocalDate date) {
	}
}
