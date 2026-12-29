package app.moly;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.atLeastOnce;
import static org.mockito.Mockito.verify;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicReference;
import org.junit.jupiter.api.BeforeEach;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Drives the real HTTP stack, security filters and PostgreSQL. Only mail and the clock are replaced. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({ TestcontainersConfiguration.class, ApiTest.TestClock.class })
abstract class ApiTest {

	@TestConfiguration
	static class TestClock {

		static final AtomicReference<Instant> NOW = new AtomicReference<>();

		@Bean
		@Primary
		Clock testClock() {
			return new Clock() {
				@Override
				public ZoneId getZone() {
					return ZoneOffset.UTC;
				}

				@Override
				public Clock withZone(ZoneId zone) {
					return this;
				}

				@Override
				public Instant instant() {
					return NOW.get();
				}
			};
		}
	}

	@Autowired
	MockMvc mvc;
	@Autowired
	JsonMapper json;
	@Autowired
	JdbcClient db;
	@MockitoBean
	JavaMailSender mail;

	@BeforeEach
	void cleanSlate() {
		TestClock.NOW.set(Instant.now().truncatedTo(ChronoUnit.MILLIS));
		db.sql("truncate users, login_codes, rate_limits, security_audit, couples restart identity cascade").update();
	}

	static void pass(Duration time) {
		TestClock.NOW.updateAndGet(now -> now.plus(time));
	}

	record Reply(int status, JsonNode body) {

		String code() {
			return body.path("code").asString("");
		}

		Reply ok() {
			assertThat(status).as("%s", body).isBetween(200, 299);
			return this;
		}

		void refused(int expected, String code) {
			assertThat(status + " " + code()).as("%s", body).isEqualTo(expected + " " + code);
		}
	}

	Reply call(HttpMethod method, String path, String token, Object body, String key) {
		try {
			var request = MockMvcRequestBuilders.request(method, path);
			if (token != null) {
				request.header("Authorization", "Bearer " + token);
			}
			if (key != null) {
				request.header("Idempotency-Key", key);
			}
			if (body != null) {
				request.contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body));
			}
			var response = mvc.perform(request).andReturn().getResponse();
			var text = response.getContentAsString();
			return new Reply(response.getStatus(), text.isEmpty() ? json.nullNode() : json.readTree(text));
		} catch (Exception e) {
			throw new IllegalStateException(e);
		}
	}

	Reply get(String path, String token) {
		return call(HttpMethod.GET, path, token, null, null);
	}

	Reply post(String path, String token, Object body) {
		return call(HttpMethod.POST, path, token, body, null);
	}

	static String newKey() {
		return UUID.randomUUID().toString();
	}

	String mailedCode() {
		var sent = ArgumentCaptor.forClass(SimpleMailMessage.class);
		verify(mail, atLeastOnce()).send(sent.capture());
		return sent.getValue().getText().replaceAll("(?s).*?(\\d{6}).*", "$1");
	}

	JsonNode signIn(String email) {
		post("/v1/auth/code", null, Map.of("email", email)).ok();
		return post("/v1/auth/verify", null, Map.of("email", email, "code", mailedCode())).ok().body();
	}

	/** A signed-in person with a saved character. */
	Person person(String name) {
		var tokens = signIn(name + "@example.com");
		var person = new Person(name, tokens.get("accessToken").asString(), tokens.get("refreshToken").asString());
		person.saveCharacter(name, Map.of("base", "bun", "skin", "honey"));
		return person;
	}

	/** Two people who both confirmed. */
	UUID pair(Person a, Person b) {
		var invite = a.post("/v1/invites", null).ok().body();
		b.post("/v1/invites/claim", Map.of("code", invite.get("code").asString())).ok();
		var confirm = "/v1/invites/" + invite.get("inviteId").asString() + "/confirm";
		a.post(confirm, Map.of("consent", true)).ok();
		assertThat(b.post(confirm, Map.of("consent", true)).ok().body().get("state").asString()).isEqualTo("PAIRED");
		return UUID.fromString(a.get("/v1/pair").ok().body().get("pairId").asString());
	}

	class Person {

		final String name;
		String token;
		String refreshToken;

		Person(String name, String token, String refreshToken) {
			this.name = name;
			this.token = token;
			this.refreshToken = refreshToken;
		}

		/** What the app does by itself when time has passed. */
		Person refreshed() {
			var tokens = ApiTest.this.post("/v1/auth/refresh", null, Map.of("refreshToken", refreshToken)).ok().body();
			token = tokens.get("accessToken").asString();
			refreshToken = tokens.get("refreshToken").asString();
			return this;
		}

		Reply get(String path) {
			return ApiTest.this.get(path, token);
		}

		Reply post(String path, Object body) {
			return ApiTest.this.post(path, token, body);
		}

		Reply delete(String path) {
			return call(HttpMethod.DELETE, path, token, null, newKey());
		}

		Reply saveCharacter(String nickname, Map<String, String> look) {
			return call(HttpMethod.PUT, "/v1/me/character", token, Map.of("nickname", nickname, "look", look), null);
		}

		Reply share(UUID pairId, String kind) {
			return share(pairId, kind, newKey());
		}

		Reply share(UUID pairId, String kind, String key) {
			return call(HttpMethod.PUT, "/v1/pair/status", token, Map.of("pairId", pairId, "kind", kind), key);
		}

		Reply send(UUID pairId, String kind) {
			return call(HttpMethod.POST, "/v1/pair/interactions", token, Map.of("pairId", pairId, "kind", kind), newKey());
		}

		Reply pause(UUID pairId, boolean paused) {
			return call(HttpMethod.PUT, "/v1/pair/sharing", token, Map.of("pairId", pairId, "paused", paused), newKey());
		}
	}
}
