package app.moly.hearts;

import java.net.URI;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Ads that somebody may watch for Hearts.
 *
 * @param on    whether there are any (MOLY_ADS). Not before the privacy policy says so
 * @param units our places for ads at AdMob, the number after the slash. They aren't secret
 * @param keys  where Google publishes what its signatures are checked with
 */
@ConfigurationProperties("moly.ads")
record AdProperties(boolean on, List<String> units, URI keys) {
}
