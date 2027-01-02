package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import app.moly.delivery.PretendApple;
import app.moly.delivery.PushSender;
import java.time.Clock;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springframework.http.HttpMethod;
import org.springframework.test.context.bean.override.convention.TestBean;
import org.springframework.test.util.ReflectionTestUtils;

/** The whole way, from a shared moment to what Apple gets. Only Apple itself is replaced. */
class PushTest extends ApiTest {

	private static final PretendApple APPLE = new PretendApple(); // as long as the server of this test

	@TestBean(name = "apnsSender")
	PushSender sender;
	@Autowired
	ApplicationContext context;

	static PushSender sender() {
		return APPLE.sender(Clock.systemUTC());
	}

	@Test
	void aMomentReachesBothAddressesAndSaysNothingAboutAnybody() {
		var mira = person("mira");
		var kai = person("kai");
		var app = "a1".repeat(32);
		var widget = "b2".repeat(68);
		call(HttpMethod.PUT, "/v1/me/device", kai.token, Map.of("platform", "IOS", "token", app, "widgetToken", widget), null).ok();
		mira.share(pair(mira, kai), "MISSING_YOU").ok();
		ReflectionTestUtils.invokeMethod(context.getBean("outboxWorker"), "deliverDue");

		assertThat(APPLE.pushes).extracting(PretendApple.Push::path).containsExactly("/3/device/" + widget, "/3/device/" + app);
		assertThat(APPLE.pushes).allSatisfy(push -> assertThat(push.toString()).doesNotContainIgnoringCase("mira").doesNotContainIgnoringCase("kai")
				.doesNotContain("MISSING"));
		assertThat(db.sql("select outcome from outbox where recipient_id = (select id from users where email = 'kai@example.com')")
				.query(String.class).single()).isEqualTo("SENT");
	}
}
