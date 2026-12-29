package app.moly.billing;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.Optional;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;
import org.springframework.stereotype.Component;

/**
 * A shop without money, for development and tests. Its receipts are plain text that anybody can write:
 * {@code offer:purchase-id[:STATE[:epoch-second]]}. The production profile refuses to start with it.
 */
@Component
@ConditionalOnProperty(name = "moly.billing", havingValue = "sandbox")
class SandboxShop implements Shop {

	private final Catalog catalog;
	private final Clock clock;

	SandboxShop(Catalog catalog, Clock clock, Environment environment) {
		if (environment.acceptsProfiles(Profiles.of("prod"))) {
			throw new IllegalStateException("MOLY_BILLING=sandbox gives paid plans away and is not allowed in production");
		}
		this.catalog = catalog;
		this.clock = clock;
	}

	@Override
	public String name() {
		return "SANDBOX";
	}

	/** Proposals. Real prices come from the stores in the buyer's own currency. */
	@Override
	public Map<String, String> prices() {
		return Map.of("smitten_monthly", "₹99", "smitten_yearly", "₹799", "devoted_monthly", "₹179", "devoted_yearly", "₹1,499",
				"evermore_lifetime", "₹4,999");
	}

	@Override
	public Optional<Confirmed> confirm(String receipt) {
		var parts = receipt.split(":");
		var offer = catalog.offers().get(parts[0]);
		if (offer == null || parts.length < 2 || !parts[1].matches("[A-Za-z0-9-]{8,64}")) {
			return Optional.empty();
		}
		try {
			var state = parts.length > 2 ? State.valueOf(parts[2]) : State.ACTIVE;
			var toldAt = parts.length > 3 ? Instant.ofEpochSecond(Long.parseLong(parts[3])) : clock.instant();
			var paid = switch (offer.period()) {
				case "month" -> Duration.ofDays(30);
				case "year" -> Duration.ofDays(365);
				default -> null;
			};
			return Optional.of(new Confirmed(parts[1], parts[0], state, paid == null ? null : toldAt.plus(paid), toldAt));
		} catch (IllegalArgumentException e) {
			return Optional.empty();
		}
	}
}
