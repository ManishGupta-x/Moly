package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;

class AuthTest extends ApiTest {

	@Test
	void sameAddressSignsBackInToTheSameAccount() {
		var first = person("mira");
		var again = signIn("  MIRA@example.com ".strip());
		assertThat(get("/v1/me", again.get("accessToken").asString()).ok().body().get("nickname").asString()).isEqualTo("mira");
		assertThat(first.get("/v1/me").status()).isEqualTo(200);
	}

	@Test
	void codeWorksOnceAndExpires() {
		post("/v1/auth/code", null, Map.of("email", "a@example.com")).ok();
		var attempt = Map.of("email", "a@example.com", "code", mailedCode());
		post("/v1/auth/verify", null, attempt).ok();
		post("/v1/auth/verify", null, attempt).refused(401, "CODE_INVALID");

		post("/v1/auth/code", null, Map.of("email", "a@example.com")).ok();
		var late = Map.of("email", "a@example.com", "code", mailedCode());
		pass(Duration.ofMinutes(10));
		post("/v1/auth/verify", null, late).refused(401, "CODE_INVALID");
	}

	@Test
	void fiveWrongGuessesBurnTheCode() {
		post("/v1/auth/code", null, Map.of("email", "a@example.com")).ok();
		var right = mailedCode();
		var wrong = right.equals("000000") ? "000001" : "000000";
		for (int i = 0; i < 5; i++) {
			post("/v1/auth/verify", null, Map.of("email", "a@example.com", "code", wrong)).refused(401, "CODE_INVALID");
		}
		post("/v1/auth/verify", null, Map.of("email", "a@example.com", "code", right)).refused(401, "CODE_INVALID");
	}

	@Test
	void codeRequestsAreRateLimitedPerAddress() {
		for (int i = 0; i < 3; i++) {
			post("/v1/auth/code", null, Map.of("email", "a@example.com")).ok();
		}
		post("/v1/auth/code", null, Map.of("email", "a@example.com")).refused(429, "TOO_MANY_REQUESTS");
		pass(Duration.ofMinutes(11));
		post("/v1/auth/code", null, Map.of("email", "a@example.com")).ok();
	}

	@Test
	void accessTokenExpiresAndRefreshRotates() {
		var mira = person("mira");
		pass(Duration.ofMinutes(31));
		mira.get("/v1/me").refused(401, "SESSION_EXPIRED");
		var next = post("/v1/auth/refresh", null, Map.of("refreshToken", mira.refreshToken)).ok().body();
		get("/v1/me", next.get("accessToken").asString()).ok();
	}

	@Test
	void lostRefreshResponseCanBeRepeatedButALateReplayEndsTheSession() {
		var mira = person("mira");
		var body = Map.of("refreshToken", mira.refreshToken);
		post("/v1/auth/refresh", null, body).ok();
		var next = post("/v1/auth/refresh", null, body).ok().body();
		pass(Duration.ofSeconds(31));
		post("/v1/auth/refresh", null, body).refused(401, "SESSION_EXPIRED");
		get("/v1/me", next.get("accessToken").asString()).refused(401, "SESSION_EXPIRED");
	}

	@Test
	void logoutEndsEveryTokenOfTheInstallation() {
		var mira = person("mira");
		var widget = mira.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		mira.post("/v1/auth/logout", null).ok();
		mira.get("/v1/me").refused(401, "SESSION_EXPIRED");
		get("/v1/widget/snapshot", widget).refused(401, "SESSION_EXPIRED");
		post("/v1/auth/refresh", null, Map.of("refreshToken", mira.refreshToken)).refused(401, "SESSION_EXPIRED");
	}

	@Test
	void widgetTokenCanOnlyReadTheSnapshot() {
		var mira = person("mira");
		var kai = person("kai");
		var pairId = pair(mira, kai);
		var widget = mira.post("/v1/me/widget-token", null).ok().body().get("token").asString();
		assertThat(get("/v1/widget/snapshot", widget).ok().body().at("/partner/nickname").asString()).isEqualTo("kai");
		get("/v1/pair", widget).refused(403, "FORBIDDEN");
		call(HttpMethod.PUT, "/v1/pair/status", widget, Map.of("pairId", pairId, "kind", "AWAKE"), newKey()).refused(403, "FORBIDDEN");
		mira.get("/v1/widget/snapshot").refused(403, "FORBIDDEN");
	}

	@Test
	void unknownCharacterChoicesAreRefusedAndMissingOnesFilledIn() {
		var mira = person("mira");
		mira.saveCharacter("Mira", Map.of("skin", "<script>")).refused(422, "INVALID_INPUT");
		mira.saveCharacter("Mira", Map.of("wings", "big")).refused(422, "INVALID_INPUT");
		mira.saveCharacter("  ", Map.of()).refused(422, "INVALID_INPUT");
		var look = mira.saveCharacter("Mira 🐰", Map.of("base", "kit")).ok().body().get("look");
		assertThat(look.get("base").asString()).isEqualTo("kit");
		assertThat(look.get("skin").asString()).isEqualTo("peach");
	}
}
