package app.moly.pair;

import java.time.Duration;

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
		BUSY(Duration.ofHours(2));

		final Duration life;

		StatusKind(Duration life) {
			this.life = life;
		}
	}

	/** Small gestures. They never change the sender's status. */
	public enum InteractionKind {
		MISS_YOU_TOO(Duration.ofHours(4)),
		HUG(Duration.ofHours(4)),
		KISS(Duration.ofHours(4)),
		FREE_NOW(Duration.ofMinutes(15)),
		BUSY_NOW(Duration.ofMinutes(30));

		final Duration life;

		InteractionKind(Duration life) {
			this.life = life;
		}
	}
}
