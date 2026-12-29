package app.moly;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.reset;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import app.moly.delivery.PushSender;
import java.time.Duration;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springframework.http.HttpMethod;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.util.ReflectionTestUtils;

class DeliveryTest extends ApiTest {

	@MockitoBean
	PushSender sender;
	@Autowired
	ApplicationContext context;

	private Person mira;
	private Person kai;

	@BeforeEach
	void pairWithOneRegisteredPhone() {
		mira = person("mira");
		kai = person("kai");
		call(HttpMethod.PUT, "/v1/me/device", kai.token, Map.of("platform", "ANDROID", "token", "push-token"), null).ok();
		when(sender.send(anyString(), anyString(), anyLong())).thenReturn(PushSender.Result.SENT);
		pair(mira, kai);
		deliver();
		reset(sender);
	}

	private void deliver() {
		ReflectionTestUtils.invokeMethod(context.getBean("outboxWorker"), "deliverDue");
	}

	private void share() {
		mira.share(java.util.UUID.fromString(mira.get("/v1/pair").body().get("pairId").asString()), "AWAKE").ok();
	}

	@Test
	void hintsGoOnlyToThePartnerAndTokensAreEncryptedAtRest() {
		when(sender.send(anyString(), anyString(), anyLong())).thenReturn(PushSender.Result.SENT);
		share();
		deliver();
		deliver();
		verify(sender, times(1)).send(eq("ANDROID"), eq("push-token"), anyLong());
		var stored = db.sql("select encrypted_token from devices").query(byte[].class).single();
		assertThat(new String(stored)).doesNotContain("push-token");
	}

	@Test
	void transientFailuresBackOffAndInvalidTokensAreForgotten() {
		when(sender.send(anyString(), anyString(), anyLong())).thenReturn(PushSender.Result.RETRY);
		share();
		deliver();
		deliver();
		verify(sender, times(1)).send(anyString(), anyString(), anyLong());
		when(sender.send(anyString(), anyString(), anyLong())).thenReturn(PushSender.Result.INVALID_TOKEN);
		pass(Duration.ofSeconds(6));
		deliver();
		assertThat(db.sql("select count(*) from devices").query(Integer.class).single()).isZero();
	}

	@Test
	void loggingOutStopsHints() {
		kai.post("/v1/auth/logout", null).ok();
		share();
		deliver();
		verify(sender, never()).send(anyString(), anyString(), anyLong());
	}
}
