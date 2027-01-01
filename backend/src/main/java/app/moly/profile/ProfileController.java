package app.moly.profile;

import app.moly.auth.Caller;
import app.moly.auth.TokenStore;
import app.moly.billing.Plans;
import app.moly.common.ApiException;
import app.moly.common.Sql;
import app.moly.hearts.Hearts;
import app.moly.pair.PairStore;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.io.IOException;
import java.time.Clock;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.core.io.ClassPathResource;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import tools.jackson.databind.json.JsonMapper;

@RestController
@RequestMapping("/v1/me")
class ProfileController {

	private final JdbcClient db;
	private final JsonMapper json;
	private final TokenStore tokens;
	private final PairStore pairs;
	private final Clock clock;
	private final Plans plans;
	private final Hearts hearts;
	private final Manifest manifest;

	ProfileController(JdbcClient db, JsonMapper json, TokenStore tokens, PairStore pairs, Clock clock, Plans plans,
			Hearts hearts) throws IOException {
		this.db = db;
		this.json = json;
		this.tokens = tokens;
		this.pairs = pairs;
		this.clock = clock;
		this.plans = plans;
		this.hearts = hearts;
		try (var in = new ClassPathResource("character-manifest.json").getInputStream()) {
			this.manifest = json.readValue(in, Manifest.class);
		}
	}

	/** {@code nickname} and {@code look} are null until the character has been saved. */
	@GetMapping
	Profile me(@AuthenticationPrincipal Caller caller) {
		return db.sql("""
				select u.id, u.nickname, c.look, c.revision from users u left join characters c on c.user_id = u.id
				where u.id = ?""").param(caller.userId())
				.query((rs, i) -> new Profile(rs.getObject("id", UUID.class), rs.getString("nickname"),
						rs.getString("look") == null ? null : json.readValue(rs.getString("look"), Look.class),
						rs.getInt("revision")))
				.single();
	}

	@PutMapping("/character")
	@Transactional
	public Profile save(@AuthenticationPrincipal Caller caller, @Valid @RequestBody SaveCharacter body) {
		var look = complete(body.look());
		var needed = plans.neededFor(look.choices());
		// Whoever still has an outfit from an earlier plan may change everything else around it.
		if (needed != null && needed.compareTo(plans.level(caller.userId())) > 0 && !wears(caller.userId(), look)) {
			throw new ApiException(HttpStatus.FORBIDDEN, "PLAN_REQUIRED", "This outfit belongs to a bigger plan");
		}
		var avatar = look.choices().get("avatar"); // only there while one is worn
		if (avatar != null && !hearts.owns(caller.userId(), avatar)) {
			throw new ApiException(HttpStatus.FORBIDDEN, "NOT_UNLOCKED", "This avatar hasn't been unlocked");
		}
		db.sql("update users set nickname = ? where id = ?").params(body.nickname().strip(), caller.userId()).update();
		db.sql("""
				insert into characters as c (user_id, look, asset_version, updated_at) values (?, ?::jsonb, ?, ?)
				on conflict (user_id) do update set look = excluded.look, asset_version = excluded.asset_version,
				  revision = c.revision + 1, updated_at = excluded.updated_at""")
				.params(caller.userId(), json.writeValueAsString(look), manifest.assetVersion(),
						Sql.ts(clock.instant())).update();
		pairs.characterChanged(caller.userId());
		return me(caller);
	}

	private boolean wears(UUID userId, Look look) {
		return db.sql("select look ->> 'outfitColor' from characters where user_id = ?").param(userId).query(String.class)
				.optional().filter(look.choices().get("outfitColor")::equals).isPresent();
	}

	/** Replaces this installation's widget token. */
	@PostMapping("/widget-token")
	TokenStore.WidgetToken widgetToken(@AuthenticationPrincipal Caller caller) {
		return tokens.issueWidgetToken(caller.sessionId());
	}

	/** Unknown choices are refused. Missing ones get the default, so an older app keeps working after a new option ships. */
	private Look complete(Look look) {
		look.choices().forEach((option, value) -> {
			if (value == null || !manifest.options().getOrDefault(option, List.of()).contains(value)) {
				throw new ApiException(HttpStatus.UNPROCESSABLE_CONTENT, "INVALID_INPUT", "Unknown character choice");
			}
		});
		var all = new HashMap<>(manifest.defaults());
		all.putAll(look.choices());
		return new Look(all);
	}

	@JsonIgnoreProperties(ignoreUnknown = true)
	record Manifest(int assetVersion, Map<String, List<String>> options, Map<String, String> defaults) {
	}

	/** {@code id} only lets one phone keep the settings of several accounts apart. */
	record Profile(UUID id, String nickname, Look look, int lookRevision) {
	}

	record SaveCharacter(
			@NotBlank @Size(max = 24) @Pattern(regexp = "[^\\p{Cntrl}]*", message = "contains control characters") String nickname,
			@NotNull Look look) {
	}
}
