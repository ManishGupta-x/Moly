package app.moly;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param secret   server-only secret that keys code digests and device-token encryption (MOLY_SECRET)
 * @param mailFrom sender address of sign-in codes (MOLY_MAIL_FROM)
 * @param hearts whether people earn Hearts (MOLY_HEARTS). While it is off nothing is counted or kept for them
 * @param newMoments whether the moments from V7 and V11 to V13 may be shared (MOLY_NEW_MOMENTS). Reading them always works
 */
@Validated
@ConfigurationProperties("moly")
public record MolyProperties(@NotBlank @Size(min = 32) String secret, @NotBlank String mailFrom, boolean newMoments, boolean hearts) {
}
