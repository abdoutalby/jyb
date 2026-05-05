package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.request.PlaceOrderRequest;
import com.thexbyte.jyb.dto.request.UpdateOrderStatusRequest;
import com.thexbyte.jyb.dto.response.OrderDTO;
import com.thexbyte.jyb.dto.response.PageResponse;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.service.impl.OrderServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
@Tag(name = "Orders", description = "Place and manage food delivery orders")
public class OrderController {

    private final OrderServiceImpl orderService;

    @PostMapping
    @Operation(summary = "Place an order")
    public ResponseEntity<ApiResponse<OrderDTO>> placeOrder(
            @Valid @RequestBody PlaceOrderRequest request,
            @AuthenticationPrincipal User customer, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Order placed successfully",
                orderService.placeOrder(customer, request), req.getRequestURI()));
    }

    @GetMapping("/my")
    @Operation(summary = "Get my orders (customer)")
    public ResponseEntity<ApiResponse<PageResponse<OrderDTO>>> getMyOrders(
            @AuthenticationPrincipal User customer, Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(orderService.listMyOrders(customer, pageable)), req.getRequestURI()));
    }

    @GetMapping("/restaurant/{restaurantId}")
    @Operation(summary = "Get restaurant orders (owner)")
    public ResponseEntity<ApiResponse<PageResponse<OrderDTO>>> getRestaurantOrders(
            @PathVariable UUID restaurantId,
            @AuthenticationPrincipal User owner, Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(orderService.listRestaurantOrders(restaurantId, owner, pageable)), req.getRequestURI()));
    }

    @GetMapping("/available")
    @Operation(summary = "Get READY orders (driver)")
    public ResponseEntity<ApiResponse<PageResponse<OrderDTO>>> getAvailableOrders(Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(orderService.listAvailableOrders(pageable)), req.getRequestURI()));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get order by ID")
    public ResponseEntity<ApiResponse<OrderDTO>> getOrder(
            @PathVariable UUID id, @AuthenticationPrincipal User requester, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(orderService.getOrder(id, requester), req.getRequestURI()));
    }

    @PatchMapping("/{id}/status")
    @Operation(summary = "Update order status")
    public ResponseEntity<ApiResponse<OrderDTO>> updateOrderStatus(
            @PathVariable UUID id,
            @Valid @RequestBody UpdateOrderStatusRequest request,
            @AuthenticationPrincipal User requester, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Order status updated",
                orderService.updateOrderStatus(id, requester, request), req.getRequestURI()));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "Cancel order")
    public ResponseEntity<ApiResponse<Void>> cancelOrder(
            @PathVariable UUID id, @AuthenticationPrincipal User requester, HttpServletRequest req) {
        orderService.cancelOrder(id, requester);
        return ResponseEntity.ok(ApiResponse.success("Order cancelled", req.getRequestURI()));
    }
}
