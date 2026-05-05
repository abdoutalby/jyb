package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.response.DriverProfileDTO;
import com.thexbyte.jyb.dto.response.OrderDTO;
import com.thexbyte.jyb.dto.response.PageResponse;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.service.impl.DriverServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/driver")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
@Tag(name = "Driver", description = "Delivery driver profile and order management")
public class DriverController {

    private final DriverServiceImpl driverService;

    @GetMapping("/profile")
    @Operation(summary = "Get my driver profile")
    public ResponseEntity<ApiResponse<DriverProfileDTO>> getProfile(
            @AuthenticationPrincipal User user, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(driverService.getProfile(user), req.getRequestURI()));
    }

    @PatchMapping("/availability")
    @Operation(summary = "Toggle availability (online/offline)")
    public ResponseEntity<ApiResponse<DriverProfileDTO>> setAvailability(
            @RequestParam boolean available,
            @AuthenticationPrincipal User user, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Availability updated", driverService.updateAvailability(user, available), req.getRequestURI()));
    }

    @PatchMapping("/location")
    @Operation(summary = "Update current location")
    public ResponseEntity<ApiResponse<DriverProfileDTO>> updateLocation(
            @RequestParam Double latitude,
            @RequestParam Double longitude,
            @AuthenticationPrincipal User user, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Location updated", driverService.updateLocation(user, latitude, longitude), req.getRequestURI()));
    }

    @GetMapping("/orders")
    @Operation(summary = "Get my assigned orders")
    public ResponseEntity<ApiResponse<PageResponse<OrderDTO>>> getMyOrders(
            @AuthenticationPrincipal User user, Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(driverService.getMyOrders(user, pageable)), req.getRequestURI()));
    }

    @GetMapping("/orders/available")
    @Operation(summary = "Get available orders to pick up (READY status)")
    public ResponseEntity<ApiResponse<PageResponse<OrderDTO>>> getAvailableOrders(Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(driverService.getAvailableOrders(pageable)), req.getRequestURI()));
    }

    @PostMapping("/orders/{orderId}/claim")
    @Operation(summary = "Claim an available order")
    public ResponseEntity<ApiResponse<OrderDTO>> claimOrder(
            @PathVariable java.util.UUID orderId,
            @AuthenticationPrincipal User user, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Order claimed successfully", driverService.claimOrder(user, orderId), req.getRequestURI()));
    }

    @PutMapping("/profile")
    @Operation(summary = "Update my driver profile")
    public ResponseEntity<ApiResponse<DriverProfileDTO>> updateProfile(
            @RequestBody com.thexbyte.jyb.dto.request.DriverProfileUpdateRequest request,
            @AuthenticationPrincipal User user, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Profile updated successfully", driverService.updateProfile(user, request), req.getRequestURI()));
    }
}
