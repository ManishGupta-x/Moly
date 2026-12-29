package app.moly.billing;

import java.time.Instant;
import java.util.Map;
import java.util.Optional;

/**
 * Asks a store whether a receipt is real. Google Play and the App Store each become one of these once the products and
 * their server credentials exist.
 */
interface Shop {

	String name();

	/** Offer to price, in the words of the shop. */
	Map<String, String> prices();

	/** Empty when the store doesn't know the receipt. */
	Optional<Confirmed> confirm(String receipt);

	/**
	 * @param reference the store's own id of the purchase, the same for every renewal
	 * @param expiresAt end of the paid time, or null for a purchase that never ends
	 * @param toldAt    when this was true according to the store
	 */
	record Confirmed(String reference, String offer, State state, Instant expiresAt, Instant toldAt) {
	}

	enum State {
		PENDING, ACTIVE, GRACE, CANCELED, EXPIRED, REFUNDED, REVOKED;

		boolean unlocks() {
			return this == ACTIVE || this == GRACE || this == CANCELED;
		}
	}
}
