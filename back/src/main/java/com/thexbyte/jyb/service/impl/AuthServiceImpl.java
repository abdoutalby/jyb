package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.request.*;
import com.thexbyte.jyb.dto.response.AuthResponse;
import com.thexbyte.jyb.entity.*;
import com.thexbyte.jyb.exception.DuplicateEmailException;
import com.thexbyte.jyb.exception.ResourceNotFoundException;
import com.thexbyte.jyb.exception.UnauthorizedActionException;
import com.thexbyte.jyb.repository.*;
import com.thexbyte.jyb.security.JwtService;
import com.thexbyte.jyb.service.AuthService;
import com.thexbyte.jyb.service.RefreshTokenService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final CustomerProfileRepository customerProfileRepository;
    private final DeliveryDriverProfileRepository driverProfileRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;
    private final RefreshTokenService refreshTokenService;

    @Override
    @Transactional
    public AuthResponse registerCustomer(RegisterCustomerRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new DuplicateEmailException("Email already registered");
        }

        User user = User.builder()
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .role(Role.CUSTOMER)
                .fullName(request.getFullName())
                .phoneNumber(request.getPhoneNumber())
                .status(UserStatus.ACTIVE) // Customers are immediately active
                .build();

        user = userRepository.saveAndFlush(user);

        // Create customer profile
        CustomerProfile profile = CustomerProfile.builder()
                .user(user)
                .build();
        customerProfileRepository.save(profile);

        String jwtToken = jwtService.generateToken(user);
        var refreshToken = refreshTokenService.createRefreshToken(user.getId());

        return AuthResponse.builder()
                .accessToken(jwtToken)
                .refreshToken(refreshToken.getToken())
                .userId(user.getId())
                .role(user.getRole())
                .status(user.getStatus())
                .message("Welcome! Your account is ready.")
                .build();
    }

    @Override
    @Transactional
    public AuthResponse registerDriver(RegisterDriverRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new DuplicateEmailException("Email already registered");
        }

        User user = User.builder()
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .role(Role.DELIVERY_DRIVER)
                .fullName(request.getFullName())
                .phoneNumber(request.getPhoneNumber())
                .status(UserStatus.INACTIVE) // Requires admin activation
                .build();

        user = userRepository.saveAndFlush(user);

        // Create driver profile
        DeliveryDriverProfile profile = DeliveryDriverProfile.builder()
                .user(user)
                .vehicleType(request.getVehicleType())
                .licenseNumber(request.getLicenseNumber())
                .zone(request.getZone())
                .build();
        driverProfileRepository.save(profile);

        String jwtToken = jwtService.generateToken(user);
        var refreshToken = refreshTokenService.createRefreshToken(user.getId());

        return AuthResponse.builder()
                .accessToken(jwtToken)
                .refreshToken(refreshToken.getToken())
                .userId(user.getId())
                .role(user.getRole())
                .status(user.getStatus())
                .message("Registration submitted. Please wait for admin approval before you can accept deliveries.")
                .build();
    }

    @Override
    @Transactional
    public AuthResponse registerRestaurantOwner(RegisterRestaurantOwnerRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new DuplicateEmailException("Email already registered");
        }

        User user = User.builder()
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .role(Role.RESTAURANT_OWNER)
                .fullName(request.getFullName())
                .phoneNumber(request.getPhoneNumber())
                .status(UserStatus.INACTIVE) // Requires admin activation
                .build();

        user = userRepository.saveAndFlush(user);

        String jwtToken = jwtService.generateToken(user);
        var refreshToken = refreshTokenService.createRefreshToken(user.getId());

        return AuthResponse.builder()
                .accessToken(jwtToken)
                .refreshToken(refreshToken.getToken())
                .userId(user.getId())
                .role(user.getRole())
                .status(user.getStatus())
                .message("Registration submitted. Please wait for admin approval to add your restaurant.")
                .build();
    }

    @Override
    public AuthResponse login(LoginRequest request) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getEmail(), request.getPassword()));
        SecurityContextHolder.getContext().setAuthentication(authentication);

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        if (user.getStatus() == UserStatus.SUSPENDED) {
            throw new UnauthorizedActionException("Your account has been suspended. Contact support for assistance.");
        }

        String message = switch (user.getStatus()) {
            case INACTIVE -> "Your account is pending admin approval.";
            case ACTIVE -> "Login successful.";
            default -> "Login successful.";
        };

        String jwtToken = jwtService.generateToken(user);
        var refreshToken = refreshTokenService.createRefreshToken(user.getId());

        return AuthResponse.builder()
                .accessToken(jwtToken)
                .refreshToken(refreshToken.getToken())
                .role(user.getRole())
                .userId(user.getId())
                .status(user.getStatus())
                .message(message)
                .build();
    }

    @Override
    @Transactional
    public AuthResponse refreshToken(com.thexbyte.jyb.dto.request.RefreshTokenRequest request) {
        RefreshToken refreshToken = refreshTokenService.findByToken(request.getRefreshToken())
                .orElseThrow(() -> new RuntimeException("Refresh token not found"));
        refreshToken = refreshTokenService.verifyExpiration(refreshToken);

        User user = refreshToken.getUser();
        String jwtToken = jwtService.generateToken(user);
        RefreshToken newRefreshToken = refreshTokenService.createRefreshToken(user.getId());

        return AuthResponse.builder()
                .accessToken(jwtToken)
                .refreshToken(newRefreshToken.getToken())
                .role(user.getRole())
                .userId(user.getId())
                .build();
    }

    @Override
    @Transactional
    public void logout(LogoutRequest request) {
        RefreshToken refreshToken = refreshTokenService.findByToken(request.getRefreshToken())
                .orElseThrow(() -> new ResourceNotFoundException("Refresh token not found"));
        refreshTokenService.deleteByUserId(refreshToken.getUser().getId());
    }
}
