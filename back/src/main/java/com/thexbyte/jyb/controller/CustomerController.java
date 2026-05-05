package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.response.AddressDTO;
import com.thexbyte.jyb.dto.request.CreateAddressRequest;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.service.impl.CustomerServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/customer")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
@Tag(name = "Customer", description = "Manage delivery addresses")
public class CustomerController {

    private final CustomerServiceImpl customerService;

    @GetMapping("/addresses")
    @Operation(summary = "Get my saved addresses")
    public ResponseEntity<ApiResponse<List<AddressDTO>>> getAddresses(
            @AuthenticationPrincipal User customer, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(customerService.getAddresses(customer), req.getRequestURI()));
    }

    @PostMapping("/addresses")
    @Operation(summary = "Add a delivery address")
    public ResponseEntity<ApiResponse<AddressDTO>> addAddress(
            @Valid @RequestBody CreateAddressRequest request,
            @AuthenticationPrincipal User customer, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Address added", customerService.addAddress(customer, request), req.getRequestURI()));
    }

    @DeleteMapping("/addresses/{id}")
    @Operation(summary = "Delete a delivery address")
    public ResponseEntity<ApiResponse<Void>> deleteAddress(
            @PathVariable UUID id, @AuthenticationPrincipal User customer, HttpServletRequest req) {
        customerService.deleteAddress(id, customer);
        return ResponseEntity.ok(ApiResponse.success("Address deleted", req.getRequestURI()));
    }

    @PatchMapping("/addresses/{id}/default")
    @Operation(summary = "Set address as default")
    public ResponseEntity<ApiResponse<AddressDTO>> setDefault(
            @PathVariable UUID id, @AuthenticationPrincipal User customer, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Default address updated", customerService.setDefaultAddress(id, customer), req.getRequestURI()));
    }
}
