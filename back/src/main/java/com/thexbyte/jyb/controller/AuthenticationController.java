package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.UserDTO;
import com.thexbyte.jyb.dto.request.*;
import com.thexbyte.jyb.dto.response.AuthResponse;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.service.AuthService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "Authentication", description = "Registration, login, logout, and token refresh")
public class AuthenticationController {

    private final AuthService authService;

    @PostMapping("/register-customer")
    @Operation(summary = "Register as customer", description = "Creates a CUSTOMER account. Immediately active.")
    public ResponseEntity<ApiResponse<AuthResponse>> registerCustomer(
            @Valid @RequestBody RegisterCustomerRequest request, HttpServletRequest httpRequest) {
        AuthResponse data = authService.registerCustomer(request);
        return ResponseEntity.ok(ApiResponse.success("Customer registered successfully", data, httpRequest.getRequestURI()));
    }

    @PostMapping("/register-driver")
    @Operation(summary = "Register as delivery driver", description = "Creates a DELIVERY_DRIVER account. Requires admin activation.")
    public ResponseEntity<ApiResponse<AuthResponse>> registerDriver(
            @Valid @RequestBody RegisterDriverRequest request, HttpServletRequest httpRequest) {
        AuthResponse data = authService.registerDriver(request);
        return ResponseEntity.ok(ApiResponse.success("Driver registration submitted", data, httpRequest.getRequestURI()));
    }

    @PostMapping("/register-restaurant-owner")
    @Operation(summary = "Register as restaurant owner", description = "Creates a RESTAURANT_OWNER account. Requires admin activation.")
    public ResponseEntity<ApiResponse<AuthResponse>> registerRestaurantOwner(
            @Valid @RequestBody RegisterRestaurantOwnerRequest request, HttpServletRequest httpRequest) {
        AuthResponse data = authService.registerRestaurantOwner(request);
        return ResponseEntity.ok(ApiResponse.success("Restaurant owner registration submitted", data, httpRequest.getRequestURI()));
    }

    @PostMapping("/login")
    @Operation(summary = "Login", description = "Authenticate with email and password. Returns JWT access and refresh tokens.")
    public ResponseEntity<ApiResponse<AuthResponse>> login(
            @Valid @RequestBody LoginRequest request, HttpServletRequest httpRequest) {
        AuthResponse data = authService.login(request);
        return ResponseEntity.ok(ApiResponse.success(data.getMessage(), data, httpRequest.getRequestURI()));
    }

    @PostMapping("/refresh")
    @Operation(summary = "Refresh token", description = "Get a new access token using a valid refresh token.")
    public ResponseEntity<ApiResponse<AuthResponse>> refreshToken(
            @Valid @RequestBody RefreshTokenRequest request, HttpServletRequest httpRequest) {
        AuthResponse data = authService.refreshToken(request);
        return ResponseEntity.ok(ApiResponse.success("Token refreshed successfully", data, httpRequest.getRequestURI()));
    }

    @GetMapping("/me")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Get current user", description = "Retrieve the authenticated user's profile.")
    public ResponseEntity<ApiResponse<UserDTO>> getCurrentUser(
            @AuthenticationPrincipal User user, HttpServletRequest httpRequest) {
        return ResponseEntity.ok(ApiResponse.success("Current user retrieved", UserDTO.fromUser(user), httpRequest.getRequestURI()));
    }

    @PostMapping("/logout")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Logout", description = "Invalidate the refresh token.")
    public ResponseEntity<ApiResponse<Void>> logout(
            @Valid @RequestBody LogoutRequest request, HttpServletRequest httpRequest) {
        authService.logout(request);
        return ResponseEntity.ok(ApiResponse.success("Logged out successfully", httpRequest.getRequestURI()));
    }
}
