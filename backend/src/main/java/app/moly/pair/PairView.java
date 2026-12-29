package app.moly.pair;

import app.moly.pair.Moments.InteractionKind;
import app.moly.pair.Moments.StatusKind;
import app.moly.profile.Look;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * Everything the couple's home needs, and the answer to every paired write.
 *
 * @param statusKinds what this server accepts right now, so apps offer nothing that would be refused
 */
public record PairView(UUID pairId, long revision, Instant serverTime, Instant pairedAt, Me me, Partner partner,
		Reaction reaction, List<StatusKind> statusKinds) {

	/** {@code statusVersion} goes back as {@code expectedVersion} on the next write. */
	public record Me(String nickname, Look look, int lookRevision, Status status, long statusVersion, boolean paused) {
	}

	/** A paused, cleared and expired status look the same: null. */
	public record Partner(String nickname, Look look, int lookRevision, Status status) {
	}

	public record Status(StatusKind kind, Instant createdAt, Instant expiresAt, long version) {
	}

	/** The latest active gesture from the partner. */
	public record Reaction(UUID id, InteractionKind kind, Instant createdAt, Instant expiresAt) {
	}

	/** The part a home-screen widget may hold. */
	public record WidgetSnapshot(UUID pairId, long revision, Instant serverTime, Partner partner) {
	}
}
