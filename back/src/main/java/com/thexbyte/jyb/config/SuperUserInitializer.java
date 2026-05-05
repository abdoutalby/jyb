package com.thexbyte.jyb.config;

import com.thexbyte.jyb.entity.Role;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.entity.UserStatus;
import com.thexbyte.jyb.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class SuperUserInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${application.superuser.email}")
    private String email;

    @Value("${application.superuser.password}")
    private String password;

    @Override
    public void run(String... args) {
        if (userRepository.findByEmail(email).isEmpty()) {
            User superUser = User.builder()
                    .email(email)
                    .password(passwordEncoder.encode(password))
                    .role(Role.SUPER_ADMIN)
                    .fullName("Super Administrator")
                    .status(UserStatus.ACTIVE)
                    .build();
            userRepository.save(superUser);
            System.out.println("Super admin created: " + email);
        }
    }
}
