package app.moly.pair;

import app.moly.auth.Caller;
import app.moly.common.RateLimiter;
import app.moly.pair.Moments.InteractionKind;
import app.moly.pair.Moments.StatusKind;
import app.moly.pair.PairService.Write;
import app.moly.pair.PairView.WidgetSnapshot;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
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

	/** The only call a widget token may make. */
	@GetMapping("/widget/snapshot")
	WidgetSnapshot snapshot(@AuthenticationPrincipal Caller caller) {
		var view = pair.view(caller.userId());
		return new WidgetSnapshot(view.pairId(), view.revision(), view.serverTime(), view.partner());
	}

	@PutMapping("/pair/status")
	PairView setStatus(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @Valid @RequestBody SetStatus body) {
		return pair.setStatus(write(caller, body.pairId(), key), body.kind(), body.durationMinutes(), body.expectedVersion());
	}

	@DeleteMapping("/pair/status")
	PairView clearStatus(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @RequestParam UUID pairId) {
		return pair.clearStatus(write(caller, pairId, key));
	}

	@PostMapping("/pair/interactions")
	PairView interact(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @Valid @RequestBody Interact body) {
		return pair.interact(write(caller, body.pairId(), key), body.kind(), body.replyToVersion());
	}

	@PutMapping("/pair/sharing")
	PairView setSharing(@AuthenticationPrincipal Caller caller, @RequestHeader(KEY) String key, @Valid @RequestBody Sharing body) {
		return pair.setPaused(write(caller, body.pairId(), key), body.paused());
	}

	@DeleteMapping("/pair")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void disconnect(@AuthenticationPrincipal Caller caller, @RequestParam UUID pairId) {
		pair.disconnect(caller.userId(), pairId);
	}

	private Write write(Caller caller, UUID pairId, String key) {
		limiter.hit("write", caller.userId(), 60, Duration.ofMinutes(1));
		if (!key.matches("[A-Za-z0-9-]{16,64}")) {
			throw new app.moly.common.ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT",
					KEY + " must be 16 to 64 letters, digits or dashes");
		}
		return new Write(caller.userId(), pairId, key);
	}

	record SetStatus(@NotNull UUID pairId, @NotNull StatusKind kind, @Min(5) @Max(1440) Integer durationMinutes,
			Long expectedVersion) {
	}

	/** {@code replyToVersion} ties the gesture to the partner status being answered. It is refused once that has passed. */
	record Interact(@NotNull UUID pairId, @NotNull InteractionKind kind, Long replyToVersion) {
	}

	record Sharing(@NotNull UUID pairId, @NotNull Boolean paused) {
	}
}
