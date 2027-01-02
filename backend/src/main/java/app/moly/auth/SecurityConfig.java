package app.moly.auth;

import app.moly.common.ApiException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.access.intercept.AuthorizationFilter;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.servlet.HandlerExceptionResolver;

@Configuration
class SecurityConfig {

	@Bean
	SecurityFilterChain apiSecurity(HttpSecurity http, TokenStore tokens,
			@Qualifier("handlerExceptionResolver") HandlerExceptionResolver errors) throws Exception {
		return http
				// No cookies are ever issued, so there is no ambient credential for CSRF to abuse.
				.csrf(AbstractHttpConfigurer::disable)
				.formLogin(AbstractHttpConfigurer::disable)
				.httpBasic(AbstractHttpConfigurer::disable)
				.logout(AbstractHttpConfigurer::disable)
				.requestCache(AbstractHttpConfigurer::disable)
				.sessionManagement(s -> s.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
				.addFilterBefore(new BearerFilter(tokens), AuthorizationFilter.class)
				.authorizeHttpRequests(a -> a
						.requestMatchers("/v1/auth/code", "/v1/auth/verify", "/v1/auth/refresh").permitAll()
						.requestMatchers("/v1/ads/verified").permitAll() // Google, which signs what it says
						.requestMatchers("/v1/purchases/news").permitAll() // RevenueCat, which brings a secret along
						.requestMatchers("/actuator/health/**", "/v3/api-docs/**", "/v3/api-docs.yaml").permitAll()
						.requestMatchers("/v1/widget/**").hasRole("WIDGET")
						.anyRequest().hasRole("APP"))
				.exceptionHandling(e -> e
						.authenticationEntryPoint((req, res, ex) -> errors.resolveException(req, res, null,
								new ApiException(HttpStatus.UNAUTHORIZED, "SESSION_EXPIRED", "Sign in again")))
						.accessDeniedHandler((req, res, ex) -> errors.resolveException(req, res, null,
								new ApiException(HttpStatus.FORBIDDEN, "FORBIDDEN", "Not allowed"))))
				.build();
	}

	/** Not a bean, otherwise the servlet container would register it a second time. */
	private static final class BearerFilter extends OncePerRequestFilter {

		private final TokenStore tokens;

		BearerFilter(TokenStore tokens) {
			this.tokens = tokens;
		}

		@Override
		protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
				throws ServletException, IOException {
			var header = request.getHeader(HttpHeaders.AUTHORIZATION);
			if (header != null && header.startsWith("Bearer ")) {
				tokens.find(header.substring(7)).ifPresent(found -> {
					var role = found.kind() == TokenStore.Kind.WIDGET ? "ROLE_WIDGET" : "ROLE_APP";
					SecurityContextHolder.getContext().setAuthentication(UsernamePasswordAuthenticationToken
							.authenticated(found.caller(), null, AuthorityUtils.createAuthorityList(role)));
				});
			}
			chain.doFilter(request, response);
		}
	}
}
