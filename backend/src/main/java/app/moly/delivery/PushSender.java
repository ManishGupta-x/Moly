package app.moly.delivery;

import java.time.Instant;

/**
 * Tells a phone that there is news. Whoever delivers it learns neither what nor from whom: also a notification says only
 * that there is something, and the phone itself finds out the rest. Apple's part is
 * {@link ApnsSender}. Android has none yet: it needs a Firebase project (see TASKS.md), and until then its widgets ask.
 */
public interface PushSender {

	enum Address {
		ANDROID, IPHONE,
		/** The widget itself. Works from iOS 26 on, also after Moly was swiped away. */
		IPHONE_WIDGET,
		/** The app again, but with a notification that can be seen. Only for who said yes to them. */
		IPHONE_ALERT
	}

	enum Result {
		SENT,
		/** Nobody is there any more. */
		INVALID_TOKEN,
		/** Our mistake, such as a wrong key. Asking again changes nothing. */
		REFUSED,
		RETRY
	}

	/** False as long as there is no key for it. */
	boolean reaches(Address address);

	/** @param until when it isn't worth hearing about any more, or null if the news itself doesn't end */
	Result send(Address address, String token, Instant until);
}
