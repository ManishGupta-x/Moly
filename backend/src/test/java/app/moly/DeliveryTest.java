package app.moly;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.clearInvocations;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.reset;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import app.moly.delivery.PushSender;
import app.moly.delivery.PushSender.Address;
import app.moly.delivery.PushSender.Result;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationContext;
import org.springframework.http.HttpMethod;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.util.ReflectionTestUtils;

class DeliveryTest extends ApiTest {

	/** Stands in for both. Google's has no key here, so it reaches nobody. */
	@MockitoBean(name = "apnsSender")
	PushSender sender;
	@Autowired
	ApplicationContext context;

	private Person mira;
	private Person kai;
	private UUID pairId;

	@BeforeEach
	void pairWithOneRegisteredPhone() {
		mira = person("mira");
		kai = person("kai");
		pairId = pair(mira, kai);
		deliver(); // nobody has a phone yet
		reset(sender);
		when(sender.reaches(any())).thenReturn(true);
		answer(Result.SENT);
		register(kai, Map.of("platform", "IOS", "token", "push-token"));
	}

	private void register(Person person, Map<String, ?> phone) {
		call(HttpMethod.PUT, "/v1/me/device", person.token, phone, null).ok();
	}

	/** Now with a widget that has its own address. */
	private void withWidget() {
		register(kai, Map.of("platform", "IOS", "token", "push-token", "widgetToken", "widget-token"));
	}

	private void answer(Result result) {
		when(sender.send(any(), anyString(), any())).thenReturn(result);
	}

	private void deliver() {
		ReflectionTestUtils.invokeMethod(context.getBean("outboxWorker"), "deliverDue");
	}

	private void share() {
		mira.share(pairId, "AWAKE").ok();
	}

	private void told(Address address, int times) {
		verify(sender, times(times)).send(eq(address), anyString(), any());
	}

	private String outcome() {
		return db.sql("select coalesce(outcome, 'PENDING') from outbox order by id desc limit 1").query(String.class).single();
	}

	private int phones() {
		return db.sql("select count(*) from devices").query(Integer.class).single();
	}

	@Test
	void hintsGoOnlyToThePartnerAndTokensAreEncryptedAtRest() {
		register(mira, Map.of("platform", "IOS", "token", "mira-token", "widgetToken", "mira-widget"));
		withWidget();
		share();
		deliver();
		deliver();
		var order = inOrder(sender); // the app then sees that the widget has the news, and lets it be
		order.verify(sender).send(Address.IPHONE_WIDGET, "widget-token", null);
		order.verify(sender).send(Address.IPHONE, "push-token", null);
		told(Address.IPHONE_WIDGET, 1);
		told(Address.IPHONE, 1);
		assertThat(outcome()).isEqualTo("SENT");
		var stored = db.sql("select encrypted_token from devices union all select encrypted_widget_token from devices")
				.query(byte[].class).list();
		assertThat(stored).hasSize(4).allSatisfy(token -> assertThat(new String(token)).doesNotContain("token").doesNotContain("widget"));
	}

	@Test
	void transientFailuresBackOffAndInvalidTokensAreForgotten() {
		answer(Result.RETRY);
		share();
		deliver();
		deliver();
		told(Address.IPHONE, 1);
		answer(Result.INVALID_TOKEN);
		pass(Duration.ofSeconds(6));
		deliver();
		told(Address.IPHONE, 2);
		assertThat(phones()).isZero();
		assertThat(outcome()).isEqualTo("GONE");
	}

	@Test
	void afterAWhileNobodyTriesAgain() {
		answer(Result.RETRY);
		share();
		for (var i = 0; i < 6; i++) {
			deliver();
			pass(Duration.ofMinutes(16));
		}
		told(Address.IPHONE, 4);
		assertThat(outcome()).isEqualTo("GAVE_UP");
		assertThat(phones()).as("it may still be there").isOne();
	}

	@Test
	void aWrongKeyIsNotTriedAgainAndCostsNobodyTheirPhone() {
		answer(Result.REFUSED);
		share();
		deliver();
		pass(Duration.ofHours(1));
		deliver();
		told(Address.IPHONE, 1);
		assertThat(outcome()).isEqualTo("REFUSED");
		assertThat(phones()).isOne();
	}

	@Test
	void loggingOutStopsHints() {
		kai.post("/v1/auth/logout", null).ok();
		share();
		deliver();
		verify(sender, never()).send(any(), anyString(), any());
		assertThat(outcome()).isEqualTo("NO_DEVICE");
	}

	@Test
	void withoutAKeyNothingIsSent() {
		when(sender.reaches(any())).thenReturn(false);
		share();
		deliver();
		verify(sender, never()).send(any(), anyString(), any());
		assertThat(outcome()).isEqualTo("PUSH_NOT_CONFIGURED");
	}

	@Test
	void theWidgetsAddressStaysUntilAppleSaysThatItIsGone() {
		withWidget();
		register(kai, Map.of("platform", "IOS", "token", "push-token")); // Moly has just started and doesn't know it yet
		when(sender.send(eq(Address.IPHONE_WIDGET), anyString(), any())).thenReturn(Result.INVALID_TOKEN);
		share();
		deliver();
		told(Address.IPHONE_WIDGET, 1);
		told(Address.IPHONE, 1);
		assertThat(outcome()).as("the app was told").isEqualTo("SENT");
		share();
		deliver();
		told(Address.IPHONE_WIDGET, 1);
		told(Address.IPHONE, 2);
	}

	@Test
	void theAppIsToldAboutThreeTimesAnHourAndTheRestTogether() {
		for (var i = 0; i < 5; i++) {
			share();
			deliver();
		}
		told(Address.IPHONE, 3);
		assertThat(outcome()).isEqualTo("PENDING");
		pass(Duration.ofMinutes(19));
		deliver();
		told(Address.IPHONE, 3);
		pass(Duration.ofMinutes(1));
		deliver();
		deliver();
		told(Address.IPHONE, 4);
		assertThat(outcome()).isEqualTo("SENT");
		pass(Duration.ofHours(1));
		mira.refreshed();
		clearInvocations(sender);
		for (var i = 0; i < 4; i++) {
			share();
			deliver();
		}
		told(Address.IPHONE, 3);
	}

	@Test
	void aWidgetHearsMoreOftenAndNobodyWaitsForTheAppThen() {
		withWidget();
		for (var i = 0; i < 5; i++) {
			share();
			deliver();
			assertThat(outcome()).isEqualTo("SENT");
		}
		told(Address.IPHONE_WIDGET, 5);
		told(Address.IPHONE, 3);
		share();
		deliver();
		told(Address.IPHONE_WIDGET, 5);
		assertThat(outcome()).isEqualTo("PENDING");
		pass(Duration.ofMinutes(10));
		deliver();
		told(Address.IPHONE_WIDGET, 6);
		assertThat(outcome()).isEqualTo("SENT");
	}

	@Test
	void whoKnowsItAlreadyIsNotToldAgain() {
		withWidget();
		when(sender.send(eq(Address.IPHONE_WIDGET), anyString(), any())).thenReturn(Result.RETRY);
		share();
		deliver();
		answer(Result.SENT);
		pass(Duration.ofSeconds(6));
		deliver();
		told(Address.IPHONE_WIDGET, 2);
		told(Address.IPHONE, 1);
		assertThat(outcome()).isEqualTo("SENT");
	}

	@Test
	void aSlowAppleHoldsNobodyUpAndNewsInBetweenIsNotLost() {
		when(sender.send(any(), anyString(), any())).thenAnswer(call -> {
			CompletableFuture.runAsync(this::share).get(5, TimeUnit.SECONDS); // would wait for Apple if the row were locked
			return Result.SENT;
		}).thenReturn(Result.SENT);
		share();
		deliver();
		assertThat(outcome()).as("there is newer news").isEqualTo("PENDING");
		deliver();
		told(Address.IPHONE, 2);
		assertThat(outcome()).isEqualTo("SENT");
	}

	@Test
	void aHintSurvivesAServerThatStopsInTheMiddle() {
		when(sender.send(any(), anyString(), any())).thenThrow(new OutOfMemoryError("the server dies")).thenReturn(Result.SENT);
		share();
		try {
			deliver();
		} catch (OutOfMemoryError expected) {
			// and starts again
		}
		deliver();
		told(Address.IPHONE, 1);
		pass(Duration.ofMinutes(5));
		deliver();
		told(Address.IPHONE, 2);
		assertThat(outcome()).isEqualTo("SENT");
	}

	@Test
	void aPhoneThatCannotBeReadDoesNotStopTheOthers() {
		db.sql("update devices set encrypted_token = ?").param(new byte[40]).update();
		share();
		kai.share(pairId, "BUSY").ok();
		register(mira, Map.of("platform", "IOS", "token", "mira-token"));
		deliver();
		verify(sender).send(Address.IPHONE, "mira-token", null);
		assertThat(db.sql("select outcome from outbox where outcome in ('SENT', 'FAILED')").query(String.class).list())
				.containsExactlyInAnyOrder("SENT", "FAILED");
	}

	@Test
	void twoSessionsOnOnePhoneHearItOnce() {
		var again = signIn("kai@example.com").get("accessToken").asString();
		call(HttpMethod.PUT, "/v1/me/device", again, Map.of("platform", "IOS", "token", "push-token"), null).ok();
		share();
		deliver();
		told(Address.IPHONE, 1);
	}

	@Test
	void thePartnerHearsThatItIsOver() {
		mira.delete("/v1/pair?pairId=" + pairId).ok();
		deliver();
		told(Address.IPHONE, 1);
		assertThat(outcome()).isEqualTo("SENT");
	}

	/** Kai's iPhone, with a widget of its own, and a yes to notifications. */
	private void withNotices() {
		register(kai, Map.of("platform", "IOS", "token", "push-token", "widgetToken", "widget-token", "alerts", true));
	}

	@Test
	void onlyWhatIsMeantForThePartnerShowsANotification() {
		withNotices();
		var shown = List.of("MISSING_YOU", "NEED_HUG", "THINKING_OF_YOU", "LOVE_YOU", "FREE_FOR_CALL", "UNWELL");
		for (var kind : List.of("MISSING_YOU", "NEED_HUG", "THINKING_OF_YOU", "LOVE_YOU", "FREE_FOR_CALL", "UNWELL", "AWAKE", "SLEEPING", "BUSY",
				"IN_MEETING", "STUDYING", "EATING", "TRAVELLING")) {
			clearInvocations(sender);
			mira.share(pairId, kind).ok();
			deliver();
			told(Address.IPHONE_ALERT, shown.contains(kind) ? 1 : 0);
			pass(Duration.ofMinutes(2));
		}
		mira.refreshed();
		for (var kind : List.of("HUG", "KISS", "HI", "MISS_YOU_TOO", "FREE_NOW", "BUSY_NOW")) {
			clearInvocations(sender);
			mira.send(pairId, kind).ok();
			deliver();
			told(Address.IPHONE_ALERT, 1);
			pass(Duration.ofMinutes(2));
		}
		clearInvocations(sender);
		mira.saveCharacter("mira", Map.of("base", "kit"));
		deliver();
		told(Address.IPHONE_ALERT, 0);
	}

	@Test
	void nobodyIsNotifiedWithoutSayingYes() {
		withWidget();
		mira.send(pairId, "HUG").ok();
		deliver();
		told(Address.IPHONE_ALERT, 0);
		told(Address.IPHONE, 1);
		withNotices();
		withWidget(); // switched off again
		mira.send(pairId, "HUG").ok();
		deliver();
		told(Address.IPHONE_ALERT, 0);
		pass(Duration.ofHours(1));
		mira.refreshed();
		kai.refreshed();
		register(kai, Map.of("platform", "ANDROID", "token", "push-token"));
		mira.send(pairId, "HUG").ok();
		deliver();
		told(Address.ANDROID_ALERT, 0);
		told(Address.ANDROID, 1);
	}

	@Test
	void anAndroidPhoneHearsTheSame() {
		register(kai, Map.of("platform", "ANDROID", "token", "push-token", "alerts", true));
		mira.share(pairId, "NEED_HUG").ok(); // for an hour
		deliver();
		verify(sender).send(Address.ANDROID_ALERT, "push-token", TestClock.NOW.get().plus(Duration.ofHours(1)));
		told(Address.ANDROID, 0); // the notification has woken it already
		mira.share(pairId, "BUSY").ok();
		deliver();
		told(Address.ANDROID_ALERT, 1);
		verify(sender).send(Address.ANDROID, "push-token", null);
		for (var other : List.of(Address.IPHONE, Address.IPHONE_ALERT, Address.IPHONE_WIDGET)) {
			told(other, 0);
		}
		assertThat(outcome()).isEqualTo("SENT");
	}

	@Test
	void anAndroidPhoneMayHearMoreAtOnceThanAnIPhone() {
		register(kai, Map.of("platform", "ANDROID", "token", "push-token"));
		for (var i = 0; i < 12; i++) {
			share();
			deliver();
		}
		told(Address.ANDROID, 10);
		pass(Duration.ofMinutes(3));
		deliver();
		told(Address.ANDROID, 11);
		assertThat(outcome()).isEqualTo("SENT");
	}

	@Test
	void aNotificationTakesThePlaceOfTheQuietOneAndEndsWithTheMoment() {
		withNotices();
		mira.share(pairId, "NEED_HUG").ok(); // for an hour
		deliver();
		verify(sender).send(Address.IPHONE_ALERT, "push-token", TestClock.NOW.get().plus(Duration.ofHours(1)));
		told(Address.IPHONE_WIDGET, 1);
		told(Address.IPHONE, 0);
		assertThat(outcome()).isEqualTo("SENT");
	}

	@Test
	void quietNewsOnTopDoesNotNotifyAgain() {
		withNotices();
		when(sender.send(eq(Address.IPHONE_WIDGET), anyString(), any())).thenReturn(Result.RETRY).thenReturn(Result.SENT);
		mira.send(pairId, "HUG").ok();
		deliver(); // the widget has to wait, so the hint stays
		told(Address.IPHONE_ALERT, 1);
		share();
		deliver();
		told(Address.IPHONE_ALERT, 1);
		told(Address.IPHONE_WIDGET, 2);
		mira.send(pairId, "KISS").ok();
		deliver();
		told(Address.IPHONE_ALERT, 2);
	}

	@Test
	void manyHugsInAMinuteAreNotAsManyNotifications() {
		withNotices();
		for (var i = 0; i < 8; i++) {
			mira.send(pairId, "HUG").ok();
			deliver();
		}
		told(Address.IPHONE_ALERT, 5);
		pass(Duration.ofMinutes(1));
		deliver();
		deliver();
		told(Address.IPHONE_ALERT, 6);
	}

	@Test
	void whatIsOverOrTakenBackNotifiesNobody() {
		withNotices();
		when(sender.send(eq(Address.IPHONE_ALERT), anyString(), any())).thenReturn(Result.RETRY);
		mira.send(pairId, "FREE_NOW").ok(); // a quarter of an hour
		deliver();
		pass(Duration.ofMinutes(16));
		deliver();
		told(Address.IPHONE_ALERT, 1);

		mira.send(pairId, "HUG").ok();
		mira.pause(pairId, true).ok();
		deliver();
		told(Address.IPHONE_ALERT, 1);
		mira.pause(pairId, false).ok();

		mira.send(pairId, "HUG").ok();
		mira.delete("/v1/pair?pairId=" + pairId).ok();
		deliver();
		told(Address.IPHONE_ALERT, 1);
	}
}
