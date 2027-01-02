package app.moly.billing;

import app.moly.common.ApiException;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/** Knows what was really paid for. Only what it says unlocks anything, never what a phone says. */
interface Shop {

	String name();

	/** Offer to price, in the words of the shop. Empty when phones get them from their own store. */
	Map<String, String> prices();

	/**
	 * What the shop knows right now.
	 *
	 * @param receipt what the phone showed, or null for a shop that knows its buyers
	 * @throws ApiException when it can't be asked, and nothing should change
	 */
	Answer ask(UUID buyer, String receipt);

	/** Whether it can say what somebody has without a receipt. */
	default boolean knowsBuyers() {
		return false;
	}

	/** Somebody's account was erased. False when the shop couldn't be told, and has to be told again. */
	default boolean forget(UUID buyer) {
		return true;
	}

	/**
	 * @param all    whether these are all purchases of the buyer. Then any other one isn't theirs any more
	 * @param toldAt when this was true according to the shop
	 */
	record Answer(List<Confirmed> purchases, boolean all, Instant toldAt) {
	}

	/**
	 * @param reference the shop's own id of the purchase, the same for every renewal
	 * @param expiresAt end of the paid time, or null for a purchase that never ends
	 */
	record Confirmed(String reference, String offer, State state, Instant expiresAt) {
	}

	enum State {
		PENDING, ACTIVE, GRACE, CANCELED, EXPIRED, REFUNDED, REVOKED;

		boolean unlocks() {
			return this == ACTIVE || this == GRACE || this == CANCELED;
		}
	}
}
