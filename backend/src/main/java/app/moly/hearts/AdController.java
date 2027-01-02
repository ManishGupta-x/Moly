package app.moly.hearts;

import app.moly.common.ApiException;
import io.swagger.v3.oas.annotations.Hidden;
import jakarta.servlet.http.HttpServletRequest;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Google calls this when somebody has watched an ad to its end. Nobody else can, see {@link AdSignature}. */
@Hidden
@RestController
class AdController {

	private static final Logger log = LoggerFactory.getLogger(AdController.class);

	private final Hearts hearts;
	private final AdProperties ads;
	private final AdSignature signature;

	AdController(Hearts hearts, AdProperties ads, AdSignature signature) {
		this.hearts = hearts;
		this.ads = ads;
		this.signature = signature;
	}

	/**
	 * Any other answer than 200 makes Google ask again, so there is one only where that helps or where it wasn't Google.
	 *
	 * @param custom the id of the ad that was announced. Missing when somebody tries the address out at AdMob
	 */
	@GetMapping("/v1/ads/verified")
	void verified(HttpServletRequest request, @RequestParam(name = "ad_unit", defaultValue = "") String unit,
			@RequestParam(name = "custom_data", defaultValue = "") String custom) {
		if (!ads.on()) {
			throw new ApiException(HttpStatus.NOT_FOUND, "NOT_FOUND", "There are no ads on this server");
		}
		if (!signature.fits(request.getQueryString())) {
			throw new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Not allowed");
		}
		UUID watch;
		try {
			watch = UUID.fromString(custom);
		} catch (IllegalArgumentException e) {
			log.info("Google has confirmed an ad that nobody announced");
			return;
		}
		// Google signs for every app there is, also for one that somebody made to fill a wallet here.
		if (!ads.units().contains(unit.substring(unit.lastIndexOf('/') + 1))) {
			log.warn("An ad was watched in a place that isn't ours");
			return;
		}
		hearts.watched(watch);
	}
}
