package app.moly.billing;

import java.net.URI;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * What RevenueCat wants to know from our server, and what our server wants to hear from RevenueCat. Only used with
 * MOLY_BILLING=revenuecat.
 *
 * @param key     a secret key of version 1 from the project there (MOLY_REVENUECAT_KEY)
 * @param hook    what RevenueCat sends along with its news, so that nobody else can (MOLY_REVENUECAT_HOOK)
 * @param host    where purchases are asked for
 * @param testing whether purchases in RevenueCat's test store count. They cost nothing, so never in production
 */
@ConfigurationProperties("moly.revenuecat")
record RevenueCatProperties(String key, String hook, URI host, boolean testing) {

	RevenueCatProperties {
		key = key == null ? "" : key.strip();
		hook = hook == null ? "" : hook.strip();
	}

	/** Not the keys, should this ever end up in a log. */
	@Override
	public String toString() {
		return "RevenueCatProperties[" + (key.isEmpty() ? "no key" : "with a key") + "]";
	}
}
