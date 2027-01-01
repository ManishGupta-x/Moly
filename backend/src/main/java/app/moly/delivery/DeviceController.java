package app.moly.delivery;

import app.moly.auth.Caller;
import app.moly.common.Crypto;
import app.moly.common.Sql;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Clock;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** One push registration per signed-in installation, with an own address for an iPhone's widget. It disappears with the session. */
@RestController
@RequestMapping("/v1/me/device")
class DeviceController {

	enum Platform {
		ANDROID, IOS
	}

	private final JdbcClient db;
	private final Crypto crypto;
	private final Clock clock;

	DeviceController(JdbcClient db, Crypto crypto, Clock clock) {
		this.db = db;
		this.crypto = crypto;
		this.clock = clock;
	}

	@PutMapping
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void register(@AuthenticationPrincipal Caller caller, @Valid @RequestBody Registration body) {
		// A phone that has just started knows its own address before it knows the widget's. Until then the old one stays.
		db.sql("""
				insert into devices (id, session_id, platform, encrypted_token, encrypted_widget_token, alerts, updated_at)
				values (?, ?, ?, ?, ?, ?, ?)
				on conflict (session_id) do update set platform = excluded.platform, encrypted_token = excluded.encrypted_token,
				  encrypted_widget_token = coalesce(excluded.encrypted_widget_token, devices.encrypted_widget_token),
				  alerts = excluded.alerts, updated_at = excluded.updated_at""")
				.params(UUID.randomUUID(), caller.sessionId(), body.platform().name(), crypto.encrypt(body.token()),
						body.widgetToken() == null ? null : crypto.encrypt(body.widgetToken()),
						Boolean.TRUE.equals(body.alerts()), Sql.ts(clock.instant())).update();
	}

	@DeleteMapping
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void unregister(@AuthenticationPrincipal Caller caller) {
		db.sql("delete from devices where session_id = ?").param(caller.sessionId()).update();
	}

	/**
	 * @param widgetToken only on an iPhone from iOS 26 on
	 * @param alerts      whether this person wants to see notifications on this phone. Without an answer: no
	 */
	record Registration(@NotNull Platform platform, @NotBlank @Size(max = 4096) String token,
			@Size(min = 1, max = 4096) String widgetToken, Boolean alerts) {
	}
}
