package app.moly.common;

import org.springframework.http.HttpStatus;

/** A refusal the client can act on. {@code code} is stable, {@code message} is for developers and logs. */
public class ApiException extends RuntimeException {

	private final HttpStatus status;
	private final String code;
	private final Long retryAfterSeconds;

	public ApiException(HttpStatus status, String code, String message) {
		this(status, code, message, null);
	}

	private ApiException(HttpStatus status, String code, String message, Long retryAfterSeconds) {
		super(message);
		this.status = status;
		this.code = code;
		this.retryAfterSeconds = retryAfterSeconds;
	}

	public static ApiException tooManyRequests(long retryAfterSeconds) {
		return new ApiException(HttpStatus.TOO_MANY_REQUESTS, "TOO_MANY_REQUESTS", "Too many attempts", retryAfterSeconds);
	}

	public HttpStatus status() {
		return status;
	}

	public String code() {
		return code;
	}

	public Long retryAfterSeconds() {
		return retryAfterSeconds;
	}
}
