package app.moly.billing;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonProperty;
import java.io.IOException;
import java.util.Map;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.ClassPathResource;
import tools.jackson.databind.json.JsonMapper;

/** The same contracts/catalog.json the apps draw their locks from. */
@JsonIgnoreProperties(ignoreUnknown = true)
public record Catalog(Map<String, Offer> offers, Map<String, Level> outfits, Hearts hearts) {

	/** What a plan unlocks. Each level includes the ones before it. */
	public enum Level {
		@JsonProperty("fond")
		FOND,
		@JsonProperty("smitten")
		SMITTEN,
		@JsonProperty("devoted")
		DEVOTED
	}

	/** @param period {@code month}, {@code year} or {@code lifetime} */
	public record Offer(String plan, Level level, String period) {
	}

	/**
	 * What coming by is worth, each seventh day in a row, and every achievement.
	 *
	 * @param ad      what watching an ad earns, for who wants to
	 * @param avatars what can be unlocked, and its price. Each is a choice for {@code avatar} in character-manifest.json
	 */
	public record Hearts(int daily, int weekly, Ad ad, Map<String, Achievement> achievements, Map<String, Integer> avatars) {
	}

	/** @param pauseMinutes how long until the next one */
	public record Ad(int reward, int pauseMinutes, int perDay) {
	}

	/** @param reward what it earns, once */
	public record Achievement(int goal, int reward) {
	}

	@Configuration
	static class Loader {

		@Bean
		Catalog catalog(JsonMapper json) throws IOException {
			try (var in = new ClassPathResource("catalog.json").getInputStream()) {
				return json.readValue(in, Catalog.class);
			}
		}
	}
}
