package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.UserDTO;
import com.thexbyte.jyb.dto.response.OrderDTO;
import com.thexbyte.jyb.dto.response.RestaurantDTO;
import com.thexbyte.jyb.dto.response.PageResponse;
import com.thexbyte.jyb.entity.OrderStatus;
import com.thexbyte.jyb.entity.Role;
import com.thexbyte.jyb.service.impl.AdminServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
@Tag(name = "Admin", description = "Platform administration — user management, restaurant verification, order oversight")
public class AdminController {

    private final AdminServiceImpl adminService;

    @GetMapping("/users")
    @Operation(summary = "List all users")
    public ResponseEntity<ApiResponse<PageResponse<UserDTO>>> listUsers(
            @RequestParam(required = false) Role role, Pageable pageable, HttpServletRequest req) {
        Page<UserDTO> users = role != null ? adminService.listUsersByRole(role, pageable) : adminService.listUsers(pageable);
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(users), req.getRequestURI()));
    }

    @PutMapping("/users/{id}/suspend")
    @Operation(summary = "Suspend a user")
    public ResponseEntity<ApiResponse<UserDTO>> suspendUser(@PathVariable UUID id, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("User suspended", adminService.suspendUser(id), req.getRequestURI()));
    }

    @PutMapping("/users/{id}/activate")
    @Operation(summary = "Activate a user")
    public ResponseEntity<ApiResponse<UserDTO>> activateUser(@PathVariable UUID id, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("User activated", adminService.activateUser(id), req.getRequestURI()));
    }

    @GetMapping("/restaurants")
    @Operation(summary = "List all restaurants")
    public ResponseEntity<ApiResponse<PageResponse<RestaurantDTO>>> listRestaurants(Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(adminService.listRestaurants(pageable)), req.getRequestURI()));
    }

    @PutMapping("/restaurants/{id}/verify")
    @Operation(summary = "Verify a restaurant")
    public ResponseEntity<ApiResponse<RestaurantDTO>> verifyRestaurant(@PathVariable UUID id, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Restaurant verified", adminService.verifyRestaurant(id), req.getRequestURI()));
    }

    @GetMapping("/orders")
    @Operation(summary = "List all orders")
    public ResponseEntity<ApiResponse<PageResponse<OrderDTO>>> listOrders(
            @RequestParam(required = false) OrderStatus status, Pageable pageable, HttpServletRequest req) {
        Page<OrderDTO> orders = status != null ? adminService.listOrdersByStatus(status, pageable) : adminService.listOrders(pageable);
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(orders), req.getRequestURI()));
    }

    @PutMapping("/orders/{orderId}/assign-driver")
    @Operation(summary = "Assign a driver to an order")
    public ResponseEntity<ApiResponse<OrderDTO>> assignDriver(
            @PathVariable UUID orderId, @RequestParam UUID driverId, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Driver assigned", adminService.assignDriver(orderId, driverId), req.getRequestURI()));
    }

    @GetMapping("/stats")
    @Operation(summary = "Get dashboard statistics")
    public ResponseEntity<ApiResponse<Map<String, Long>>> getStats(HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(adminService.getDashboardStats(), req.getRequestURI()));
    }
}
