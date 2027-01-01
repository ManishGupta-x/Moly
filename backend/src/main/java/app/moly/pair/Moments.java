package app.moly.pair;

import java.time.Duration;
import java.util.Arrays;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Pattern;

/** The shared vocabulary. Clients map these names to artwork and words, and treat unknown ones as neutral. */
public final class Moments {

	private Moments() {
	}

	/** One current status per person. The duration is the default when the sender doesn't pick one. */
	public enum StatusKind {
		AWAKE(Duration.ofHours(2)),
		SLEEPING(Duration.ofHours(8)),
		MISSING_YOU(Duration.ofHours(4)),
		FREE_FOR_CALL(Duration.ofMinutes(30)),
		BUSY(Duration.ofHours(1)),
		IN_MEETING(Duration.ofMinutes(30)),
		STUDYING(Duration.ofMinutes(60)),
		FOCUSING(Duration.ofMinutes(45)),
		ON_MY_WAY(Duration.ofMinutes(30)),
		TRAVELLING(Duration.ofHours(4)),
		TAKING_BREAK(Duration.ofMinutes(15)),
		NEED_HUG(Duration.ofMinutes(60)),
		THINKING_OF_YOU(Duration.ofHours(4)),
		LOVE_YOU(Duration.ofHours(4)),
		EATING(Duration.ofMinutes(30)),
		WORKING_OUT(Duration.ofMinutes(60)),
		WATCHING(Duration.ofMinutes(60)),
		GAMING(Duration.ofMinutes(60)),
		UNWELL(Duration.ofHours(4)),
		/** Named by whoever shares it. The only one that comes with an {@link Own}. */
		OWN(Duration.ofMinutes(60));

		/** What every released server understands. The rest is only accepted once it is switched on. */
		static final List<StatusKind> FIRST = List.of(AWAKE, SLEEPING, MISSING_YOU, FREE_FOR_CALL, BUSY);

		/** What is meant for the partner, and not only about the day. These may show a notification. */
		static final Set<StatusKind> CLOSE = EnumSet.of(MISSING_YOU, NEED_HUG, THINKING_OF_YOU, LOVE_YOU, FREE_FOR_CALL, UNWELL);

		final Duration life;

		StatusKind(Duration life) {
			this.life = life;
		}

		/** Null for a moment that a newer server stored. It is shown as nothing instead of failing. */
		static StatusKind find(String name) {
			return Arrays.stream(values()).filter(k -> k.name().equals(name)).findFirst().orElse(null);
		}
	}

	/**
	 * What someone calls a moment of their own.
	 *
	 * @param sign the name of a picture that the apps bring along, like {@code eating}, or one emoji
	 */
	public record Own(String title, String sign) {

		private static final Pattern SIGN = Pattern.compile("[a-z]{2,20}"
				+ "|(?=.*[\\p{IsExtended_Pictographic}\\x{1F1E6}-\\x{1F1FF}])[\\p{IsEmoji}\\p{IsEmoji_Component}&&[^0-9#*]]{1,16}");

		boolean valid() {
			return title != null && !title.isBlank() && sign != null && SIGN.matcher(sign).matches();
		}
	}

	/** Small gestures. They never change the sender's status. */
	public enum InteractionKind {
		MISS_YOU_TOO(Duration.ofHours(4)),
		HUG(Duration.ofHours(4)),
		KISS(Duration.ofHours(4)),
		HI(Duration.ofHours(4)),
		FREE_NOW(Duration.ofMinutes(15)),
		BUSY_NOW(Duration.ofMinutes(30));

		final Duration life;

		InteractionKind(Duration life) {
			this.life = life;
		}
	}
}
