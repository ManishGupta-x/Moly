package app.moly;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.SerializationFeature;

/** Keeps contracts/openapi/moly.json equal to the running API. Refresh it with -Dcontracts.write=true. */
class OpenApiTest extends ApiTest {

	@Test
	void publishedContractIsCurrent() throws Exception {
		var file = Path.of("..", "contracts", "openapi", "moly.json");
		var actual = json.rebuild().enable(SerializationFeature.INDENT_OUTPUT).build()
				.writeValueAsString(get("/v3/api-docs", null).ok().body()).replace("\r\n", "\n") + "\n";
		if (Boolean.getBoolean("contracts.write")) {
			Files.writeString(file, actual);
		}
		assertThat(file).exists();
		assertThat(Files.readString(file).replace("\r\n", "\n")).isEqualTo(actual);
	}
}
