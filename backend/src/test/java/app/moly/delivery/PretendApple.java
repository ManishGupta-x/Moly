package app.moly.delivery;

import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.KeyStore;
import java.security.spec.ECGenParameterSpec;
import java.time.Clock;
import java.time.Duration;
import java.util.ArrayDeque;
import java.util.Base64;
import java.util.Comparator;
import java.util.Deque;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import java.util.concurrent.CopyOnWriteArrayList;
import javax.net.ssl.SSLContext;
import javax.net.ssl.TrustManagerFactory;
import org.apache.catalina.startup.Tomcat;
import org.apache.coyote.http2.Http2Protocol;
import org.apache.tomcat.util.net.SSLHostConfig;
import org.apache.tomcat.util.net.SSLHostConfigCertificate;

/** Stands in for Apple's push server: HTTP/2 over TLS, like the real one. It answers 200 unless told otherwise. */
public final class PretendApple implements AutoCloseable {

	public record Push(String protocol, String method, String path, Map<String, String> headers, String body) {
	}

	private record Reply(int status, String reason) {
	}

	private final Tomcat server = new Tomcat();
	private final Path folder;
	private final SSLContext trust;
	private final KeyPair key;
	private final Deque<Reply> next = new ArrayDeque<>();
	public final List<Push> pushes = new CopyOnWriteArrayList<>();

	public PretendApple() {
		try {
			folder = Files.createTempDirectory("pretend-apple");
			var store = folder.resolve("server.p12");
			var made = new ProcessBuilder(System.getProperty("java.home") + "/bin/keytool", "-genkeypair", "-alias", "apple",
					"-keyalg", "EC", "-groupname", "secp256r1", "-dname", "CN=localhost", "-ext", "san=dns:localhost",
					"-storetype", "PKCS12", "-keystore", store.toString(), "-storepass", "pretend")
					.redirectErrorStream(true).redirectOutput(ProcessBuilder.Redirect.DISCARD).start();
			if (made.waitFor() != 0) {
				throw new IllegalStateException("keytool failed");
			}
			var known = KeyStore.getInstance(store.toFile(), "pretend".toCharArray());
			var anchors = KeyStore.getInstance("PKCS12");
			anchors.load(null, null);
			anchors.setCertificateEntry("apple", known.getCertificate("apple"));
			var trusted = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm());
			trusted.init(anchors);
			trust = SSLContext.getInstance("TLS");
			trust.init(null, trusted.getTrustManagers(), null);
			var generator = KeyPairGenerator.getInstance("EC");
			generator.initialize(new ECGenParameterSpec("secp256r1"));
			key = generator.generateKeyPair();
			start(store);
		} catch (RuntimeException e) {
			throw e;
		} catch (Exception e) {
			throw new IllegalStateException(e);
		}
	}

	private void start(Path store) throws Exception {
		server.setBaseDir(folder.toString());
		server.setPort(0);
		var certificate = new SSLHostConfig();
		var part = new SSLHostConfigCertificate(certificate, SSLHostConfigCertificate.Type.EC);
		part.setCertificateKeystoreFile(store.toString());
		part.setCertificateKeystorePassword("pretend");
		part.setCertificateKeyAlias("apple");
		certificate.addCertificate(part);
		var connector = server.getConnector();
		connector.setScheme("https");
		connector.setSecure(true);
		connector.setProperty("SSLEnabled", "true");
		connector.addSslHostConfig(certificate);
		connector.addUpgradeProtocol(new Http2Protocol());
		var context = server.addContext("", folder.toString());
		Tomcat.addServlet(context, "push", new HttpServlet() {
			@Override
			protected void service(HttpServletRequest request, HttpServletResponse response) throws IOException {
				var headers = new TreeMap<String, String>();
				request.getHeaderNames().asIterator()
						.forEachRemaining(name -> headers.put(name.toLowerCase(Locale.ROOT), request.getHeader(name)));
				pushes.add(new Push(request.getProtocol(), request.getMethod(), request.getRequestURI(), headers,
						new String(request.getInputStream().readAllBytes(), StandardCharsets.UTF_8)));
				Reply reply;
				synchronized (next) {
					reply = next.poll();
				}
				if (reply != null) {
					response.setStatus(reply.status());
					response.getWriter().write("{\"reason\":\"" + reply.reason() + "\"}");
				}
			}
		});
		context.addServletMappingDecoded("/*", "push");
		server.start();
	}

	/** What the next push hears, and then the one after it. */
	void answers(int status, String reason) {
		synchronized (next) {
			next.add(new Reply(status, reason));
		}
	}

	String host() {
		return "https://localhost:" + server.getConnector().getLocalPort();
	}

	/** One that trusts this server's certificate. */
	HttpClient client() {
		return HttpClient.newBuilder().sslContext(trust).connectTimeout(Duration.ofSeconds(5)).build();
	}

	/** The real sender, with this server in Apple's place. */
	public PushSender sender(Clock clock) {
		return new ApnsSender(new ApnsProperties(keyFile(), "KEY4567890", "TEAM567890", "app.moly.moly", URI.create(host())), clock, client());
	}

	KeyPair key() {
		return key;
	}

	/** Like the .p8 file from the developer account. */
	String keyFile() {
		return "-----BEGIN PRIVATE KEY-----\n" + Base64.getMimeEncoder(64, new byte[] { '\n' }).encodeToString(key.getPrivate().getEncoded())
				+ "\n-----END PRIVATE KEY-----\n";
	}

	@Override
	public void close() {
		try {
			server.stop();
			server.destroy();
			try (var files = Files.walk(folder)) {
				files.sorted(Comparator.reverseOrder()).map(Path::toFile).forEach(File::delete);
			}
		} catch (Exception e) {
			throw new IllegalStateException(e);
		}
	}
}
