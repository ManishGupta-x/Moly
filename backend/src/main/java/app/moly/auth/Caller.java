package app.moly.auth;

import java.util.UUID;

/** The authenticated installation. Every handler derives the actor from this and never from the request. */
public record Caller(UUID userId, UUID sessionId) {
}
