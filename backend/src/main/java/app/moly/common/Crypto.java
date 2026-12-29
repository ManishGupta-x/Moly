package app.moly.common;

import app.moly.MolyProperties;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.Mac;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.stereotype.Component;

@Component
public class Crypto {

	/** No 0/O, 1/I/L or U, so a code survives being read aloud. */
	private static final String CODE_ALPHABET = "23456789ABCDEFGHJKMNPQRSTVWXYZ";
	private static final int IV_BYTES = 12;

	private final SecureRandom random = new SecureRandom();
	private final byte[] secret;
	private final SecretKeySpec deviceKey;

	Crypto(MolyProperties properties) {
		this.secret = properties.secret().getBytes(StandardCharsets.UTF_8);
		this.deviceKey = new SecretKeySpec(keyed("device-token-key", ""), "AES");
	}

	public String newToken() {
		var bytes = new byte[32];
		random.nextBytes(bytes);
		return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
	}

	public String newSignInCode() {
		return "%06d".formatted(random.nextInt(1_000_000));
	}

	public String newInviteCode() {
		return random.ints(8, 0, CODE_ALPHABET.length())
				.collect(StringBuilder::new, (s, i) -> s.append(CODE_ALPHABET.charAt(i)), StringBuilder::append)
				.toString();
	}

	/** For high-entropy tokens, where a plain hash is enough. */
	public byte[] sha256(String value) {
		try {
			return MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8));
		} catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}

	/** For guessable values (short codes, addresses). {@code purpose} keeps the uses apart. */
	public byte[] keyed(String purpose, String value) {
		try {
			var mac = Mac.getInstance("HmacSHA256");
			mac.init(new SecretKeySpec(secret, "HmacSHA256"));
			mac.update(purpose.getBytes(StandardCharsets.UTF_8));
			mac.update((byte) 0);
			return mac.doFinal(value.getBytes(StandardCharsets.UTF_8));
		} catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}

	public byte[] encrypt(String value) {
		var iv = new byte[IV_BYTES];
		random.nextBytes(iv);
		var sealed = aes(Cipher.ENCRYPT_MODE, iv, value.getBytes(StandardCharsets.UTF_8));
		return ByteBuffer.allocate(iv.length + sealed.length).put(iv).put(sealed).array();
	}

	public String decrypt(byte[] value) {
		var iv = java.util.Arrays.copyOf(value, IV_BYTES);
		var body = java.util.Arrays.copyOfRange(value, IV_BYTES, value.length);
		return new String(aes(Cipher.DECRYPT_MODE, iv, body), StandardCharsets.UTF_8);
	}

	private byte[] aes(int mode, byte[] iv, byte[] input) {
		try {
			var cipher = Cipher.getInstance("AES/GCM/NoPadding");
			cipher.init(mode, deviceKey, new GCMParameterSpec(128, iv));
			return cipher.doFinal(input);
		} catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}
}
