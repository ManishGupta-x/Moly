package app.moly.delivery;

/**
 * Delivers a content-free "something changed" hint. There is deliberately no implementation yet: it needs a
 * Firebase project (see TASKS.md). Until a bean exists the worker records PUSH_NOT_CONFIGURED and clients rely
 * on scheduled refresh and on opening the app.
 */
public interface PushSender {

	enum Result {
		SENT, INVALID_TOKEN, RETRY
	}

	Result send(String platform, String token, long revision);
}
