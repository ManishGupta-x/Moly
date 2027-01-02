package app.moly.delivery;

import java.net.URI;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * What Google wants to know from a server that sends pushes to Android phones. Without a key there are none.
 *
 * @param key  the .json file of a service account from the Firebase project, as text (MOLY_FCM_KEY)
 * @param host where pushes go
 * @param auth where the key is exchanged for a pass
 */
@ConfigurationProperties("moly.fcm")
record FcmProperties(String key, URI host, URI auth) {

	FcmProperties {
		key = key == null ? "" : key.strip();
	}

	boolean on() {
		return !key.isEmpty();
	}

	/** Not the key, should this ever end up in a log. */
	@Override
	public String toString() {
		return "FcmProperties[" + (on() ? "on" : "off") + "]";
	}
}
