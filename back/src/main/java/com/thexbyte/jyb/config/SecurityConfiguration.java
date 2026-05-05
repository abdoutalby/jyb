package com.thexbyte.jyb.config;

import com.thexbyte.jyb.security.CustomAccessDeniedHandler;
import com.thexbyte.jyb.security.CustomAuthenticationEntryPoint;
import com.thexbyte.jyb.security.JwtAuthenticationFilter;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import java.util.Arrays;
import java.util.List;

@Configuration
@EnableWebSecurity
@RequiredArgsConstructor
@EnableMethodSecurity
public class SecurityConfiguration {

    private final JwtAuthenticationFilter jwtAuthFilter;
    private final AuthenticationProvider authenticationProvider;
    private final CustomAuthenticationEntryPoint authenticationEntryPoint;
    private final CustomAccessDeniedHandler accessDeniedHandler;

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(AbstractHttpConfigurer::disable)
                .cors(cors -> cors.configurationSource(corsConfigurationSource()))
                .authorizeHttpRequests(auth -> auth
                        // Public endpoints
                        .requestMatchers(
                                "/api/auth/**",
                                "/v3/api-docs/**",
                                "/swagger-ui/**",
                                "/swagger-ui.html")
                        .permitAll()
                        // Public read-only restaurant & menu browsing
                        .requestMatchers(org.springframework.http.HttpMethod.GET,
                                "/api/restaurants/**",
                                "/api/reviews/**")
                        .permitAll()
                        // Admin only
                        .requestMatchers("/api/admin/**")
                        .hasAnyAuthority("SUPER_ADMIN", "ADMIN")
                        // Restaurant owner actions
                        .requestMatchers("/api/restaurants/**")
                        .hasAnyAuthority("RESTAURANT_OWNER", "ADMIN", "SUPER_ADMIN")
                        // Driver actions
                        .requestMatchers("/api/driver/**")
                        .hasAnyAuthority("DELIVERY_DRIVER", "ADMIN", "SUPER_ADMIN")
                        // Customer actions
                        .requestMatchers("/api/customer/**")
                        .hasAnyAuthority("CUSTOMER", "ADMIN", "SUPER_ADMIN")
                        // Orders — accessible by customer, restaurant owner, driver, admin
                        .requestMatchers("/api/orders/**")
                        .hasAnyAuthority("CUSTOMER", "RESTAURANT_OWNER", "DELIVERY_DRIVER", "ADMIN", "SUPER_ADMIN")
                        // Reviews — write by customers
                        .requestMatchers("/api/reviews/**")
                        .hasAnyAuthority("CUSTOMER", "ADMIN", "SUPER_ADMIN")
                        .anyRequest().authenticated())
                .sessionManagement(session -> session
                        .sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .exceptionHandling(exception -> exception
                        .authenticationEntryPoint(authenticationEntryPoint)
                        .accessDeniedHandler(accessDeniedHandler))
                .authenticationProvider(authenticationProvider)
                .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration configuration = new CorsConfiguration();
        configuration.setAllowedOrigins(List.of("*")); // Restrict in production
        configuration.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"));
        configuration.setAllowedHeaders(Arrays.asList("authorization", "content-type", "x-auth-token"));
        configuration.setExposedHeaders(List.of("x-auth-token"));
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", configuration);
        return source;
    }
}
