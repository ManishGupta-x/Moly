package app.moly.billing;

import app.moly.auth.Caller;
import app.moly.billing.Plans.PlanView;
import app.moly.common.RateLimiter;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.Duration;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/v1")
class PlanController {

	private final Plans plans;
	private final Purchases purchases;
	private final RateLimiter limiter;

	PlanController(Plans plans, Purchases purchases, RateLimiter limiter) {
		this.plans = plans;
		this.purchases = purchases;
		this.limiter = limiter;
	}

	@GetMapping("/plan")
	PlanView plan(@AuthenticationPrincipal Caller caller) {
		return plans.view(caller.userId());
	}

	/** Also how a purchase is restored: the app shows the receipts its store still has. */
	@PostMapping("/purchases")
	PlanView purchase(@AuthenticationPrincipal Caller caller, @Valid @RequestBody Receipt body) {
		limiter.hit("purchase", caller.userId(), 10, Duration.ofMinutes(1));
		purchases.show(caller.userId(), body.store(), body.receipt());
		return plans.view(caller.userId());
	}

	record Receipt(@NotBlank @Size(max = 16) String store, @NotBlank @Size(max = 8192) String receipt) {
	}
}
