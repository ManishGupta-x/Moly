package app.moly.pair;

import app.moly.pair.Moments.InteractionKind;
import app.moly.pair.Moments.StatusKind;
import app.moly.profile.Look;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * Everything the couple's home needs, and the answer to every paired write.
 *
 * @param togetherSince the day they count from, null while nobody has entered one. A day on the calendar without a time zone,
 *     so it is the same one for both
 * @param statusKinds what this server accepts right now, so apps offer nothing that would be refused
 */
public record PairView(UUID pairId, long revision, Instant serverTime, Instant pairedAt, LocalDate togetherSince, Me me,
		Partner partner, Reaction reaction, List<StatusKind> statusKinds) {

	/** {@code statusVersion} goes back as {@code expectedVersion} on the next write. */
	public record Me(String nickname, Look look, int lookRevision, Status status, long statusVersion, boolean paused) {
	}

	/** A paused, cleared and expired status look the same: null. */
	public record Partner(String nickname, Look look, int lookRevision, Status status) {
	}

	/** {@code title} and {@code sign} only come with a moment that people named themselves, see {@link Moments.Own}. */
	public record Status(StatusKind kind, String title, String sign, Instant createdAt, Instant expiresAt, long version) {
	}

	/** The latest active gesture from the partner. */
	public record Reaction(UUID id, InteractionKind kind, Instant createdAt, Instant expiresAt) {
	}

	/**
	 * The part a home-screen widget may hold.
	 *
	 * @param canSend whether the widget's button works right now. Not while this person has paused sharing
	 */
	public record WidgetSnapshot(UUID pairId, long revision, Instant serverTime, LocalDate togetherSince, Partner partner,
			Reaction reaction, boolean canSend) {

		static WidgetSnapshot of(PairView view) {
			return new WidgetSnapshot(view.pairId(), view.revision(), view.serverTime(), view.togetherSince(), view.partner(),
					view.reaction(), !view.me().paused());
		}
	}
}
