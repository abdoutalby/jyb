package com.thexbyte.jyb.service;

import com.thexbyte.jyb.dto.request.LoginRequest;
import com.thexbyte.jyb.dto.request.LogoutRequest;
import com.thexbyte.jyb.dto.request.RefreshTokenRequest;
import com.thexbyte.jyb.dto.request.RegisterCustomerRequest;
import com.thexbyte.jyb.dto.request.RegisterDriverRequest;
import com.thexbyte.jyb.dto.request.RegisterRestaurantOwnerRequest;
import com.thexbyte.jyb.dto.response.AuthResponse;

public interface AuthService {
    AuthResponse registerCustomer(RegisterCustomerRequest request);
    AuthResponse registerDriver(RegisterDriverRequest request);
    AuthResponse registerRestaurantOwner(RegisterRestaurantOwnerRequest request);
    AuthResponse login(LoginRequest request);
    AuthResponse refreshToken(RefreshTokenRequest request);
    void logout(LogoutRequest request);
}
