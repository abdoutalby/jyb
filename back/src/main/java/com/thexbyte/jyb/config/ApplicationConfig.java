package com.thexbyte.jyb.config;

import com.thexbyte.jyb.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableHandlerMethodArgumentResolver;
import org.springframework.data.web.SortHandlerMethodArgumentResolver;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.support.WebDataBinderFactory;
import org.springframework.web.context.request.NativeWebRequest;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.method.support.ModelAndViewContainer;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

@Configuration
@RequiredArgsConstructor
public class ApplicationConfig implements WebMvcConfigurer {

    private final UserRepository repository;

    @Bean
    public UserDetailsService userDetailsService() {
        return username -> repository.findByEmail(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
    }

    @Bean
    public AuthenticationProvider authenticationProvider() {
        DaoAuthenticationProvider authProvider = new DaoAuthenticationProvider(userDetailsService());
        authProvider.setPasswordEncoder(passwordEncoder());
        return authProvider;
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration config) throws Exception {
        return config.getAuthenticationManager();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        SortHandlerMethodArgumentResolver sortResolver = new SafeSortHandlerMethodArgumentResolver();
        sortResolver.setFallbackSort(Sort.unsorted());
        resolvers.add(sortResolver);

        PageableHandlerMethodArgumentResolver pageableResolver = new SafePageableHandlerMethodArgumentResolver(sortResolver);
        resolvers.add(pageableResolver);
    }

    public static class SafeSortHandlerMethodArgumentResolver extends SortHandlerMethodArgumentResolver {
        @Override
        public Sort resolveArgument(org.springframework.core.MethodParameter parameter,
                                     ModelAndViewContainer mavContainer,
                                     NativeWebRequest webRequest,
                                     WebDataBinderFactory binderFactory) {
            try {
                Sort sort = super.resolveArgument(parameter, mavContainer, webRequest, binderFactory);
                if (sort != null && sort.isSorted()) {
                    for (Sort.Order order : sort) {
                        if (isInvalidProperty(order.getProperty())) return Sort.unsorted();
                    }
                }
                return sort;
            } catch (Exception e) {
                return Sort.unsorted();
            }
        }

        private boolean isInvalidProperty(String property) {
            return property == null || property.isEmpty() ||
                   property.contains("[") || property.contains("]") ||
                   property.startsWith("\"") ||
                   property.equals("ASC") || property.equals("DESC");
        }
    }

    public static class SafePageableHandlerMethodArgumentResolver extends PageableHandlerMethodArgumentResolver {
        private static final int MAX_PAGE = 10000;
        private static final int MAX_SIZE = 100;
        private static final Pageable DEFAULT_PAGEABLE = PageRequest.of(0, 20);

        public SafePageableHandlerMethodArgumentResolver(SortHandlerMethodArgumentResolver sortResolver) {
            super(sortResolver);
            setMaxPageSize(MAX_SIZE);
        }

        @Override
        public Pageable resolveArgument(org.springframework.core.MethodParameter parameter,
                                         ModelAndViewContainer mavContainer,
                                         NativeWebRequest webRequest,
                                         WebDataBinderFactory binderFactory) {
            try {
                Pageable pageable = super.resolveArgument(parameter, mavContainer, webRequest, binderFactory);
                if (pageable == null) return DEFAULT_PAGEABLE;
                long offset = pageable.getOffset();
                if (offset > Integer.MAX_VALUE || pageable.getPageNumber() > MAX_PAGE) return DEFAULT_PAGEABLE;
                return pageable;
            } catch (Exception e) {
                return DEFAULT_PAGEABLE;
            }
        }
    }
}
