package app.moly.delivery;

import java.net.URI;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * What Apple wants to know from a server that sends pushes. Without a key there are none.
 *
 * @param key    the .p8 file from the developer account, as text (MOLY_APNS_KEY)
 * @param keyId  the ten characters that the file is named after (MOLY_APNS_KEY_ID)
 * @param teamId the ten characters of the account (MOLY_APNS_TEAM_ID)
 * @param topic  the id of the app
 */
@ConfigurationProperties("moly.apns")
record ApnsProperties(String key, String keyId, String teamId, String topic, URI host) {

	ApnsProperties {
		key = key == null ? "" : key.strip();
		keyId = keyId == null ? "" : keyId.strip();
		teamId = teamId == null ? "" : teamId.strip();
		if (!(key + keyId + teamId).isEmpty()) {
			if (key.isEmpty() || !keyId.matches("[A-Z0-9]{10}") || !teamId.matches("[A-Z0-9]{10}")) {
				throw new IllegalArgumentException("Pushes need all three: the file MOLY_APNS_KEY, and MOLY_APNS_KEY_ID "
						+ "and MOLY_APNS_TEAM_ID with ten capital letters and digits each");
			}
		}
	}

	boolean on() {
		return !key.isEmpty();
	}

	/** Not the key, should this ever end up in a log. */
	@Override
	public String toString() {
		return "ApnsProperties[" + (on() ? "on" : "off") + "]";
	}
}
