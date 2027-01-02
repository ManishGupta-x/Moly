package app.moly.hearts;

import app.moly.auth.Caller;
import app.moly.common.RateLimiter;
import app.moly.hearts.Hearts.AdWatch;
import app.moly.hearts.Hearts.HeartsView;
import app.moly.hearts.Hearts.HistoryView;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Duration;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Everybody sees and fills only their own wallet. A widget's token can't get here. */
@RestController
@RequestMapping("/v1/hearts")
class HeartsController {

	private final Hearts hearts;
	private final RateLimiter limiter;

	HeartsController(Hearts hearts, RateLimiter limiter) {
		this.hearts = hearts;
		this.limiter = limiter;
	}

	@GetMapping
	HeartsView view(@AuthenticationPrincipal Caller caller, @RequestParam(required = false) String zone) {
		return hearts.view(caller.userId(), zone);
	}

	/** Somebody collects what today has for them. Never called by an app on its own. */
	@PostMapping("/check-in")
	HeartsView checkIn(@AuthenticationPrincipal Caller caller, @Valid @RequestBody CheckIn body) {
		limiter.hit("check-in", caller.userId(), 30, Duration.ofMinutes(1));
		return hearts.checkIn(caller.userId(), body.zone());
	}

	@PostMapping("/unlock")
	HeartsView unlock(@AuthenticationPrincipal Caller caller, @RequestParam(required = false) String zone,
			@Valid @RequestBody Unlock body) {
		limiter.hit("unlock", caller.userId(), 30, Duration.ofMinutes(1));
		return hearts.unlock(caller.userId(), body.item(), body.price(), zone);
	}

	@PostMapping("/collect")
	HeartsView collect(@AuthenticationPrincipal Caller caller, @RequestParam(required = false) String zone,
			@Valid @RequestBody Collect body) {
		limiter.hit("collect", caller.userId(), 30, Duration.ofMinutes(1));
		return hearts.collect(caller.userId(), body.achievement(), zone);
	}

	/** Before an ad is shown. What comes back has to go to Google with it. */
	@PostMapping("/ads")
	AdWatch announce(@AuthenticationPrincipal Caller caller) {
		limiter.hit("ad", caller.userId(), 30, Duration.ofHours(1));
		return hearts.announce(caller.userId());
	}

	@GetMapping("/history")
	HistoryView history(@AuthenticationPrincipal Caller caller, @RequestParam(required = false) Long before) {
		return hearts.history(caller.userId(), before);
	}

	record Collect(@NotBlank @Size(max = 20) String achievement) {
	}

	/** @param price what the app showed for it */
	record Unlock(@NotBlank @Size(max = 20) String item, @NotNull Integer price) {
	}

	/** @param zone the phone's time zone, like {@code Asia/Kolkata}. It decides when a day begins, the server's clock does the rest */
	record CheckIn(@NotBlank @Size(max = 64) String zone) {
	}
}
