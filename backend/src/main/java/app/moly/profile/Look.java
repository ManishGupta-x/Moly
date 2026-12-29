package app.moly.profile;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonValue;
import java.util.Map;
import java.util.TreeMap;

/** Semantic choices such as {@code skin -> honey}. The allowed ones live in contracts/character-manifest.json. */
public record Look(@JsonValue Map<String, String> choices) {

	@JsonCreator(mode = JsonCreator.Mode.DELEGATING)
	public Look {
		choices = new TreeMap<>(choices);
	}

	public Look with(String option, String value) {
		var changed = new TreeMap<>(choices);
		changed.put(option, value);
		return new Look(changed);
	}
}
