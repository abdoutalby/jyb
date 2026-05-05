package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.request.CreateRestaurantRequest;
import com.thexbyte.jyb.dto.response.RestaurantDTO;
import com.thexbyte.jyb.dto.response.PageResponse;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.service.impl.RestaurantServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

@RestController
@RequestMapping("/api/restaurants")
@RequiredArgsConstructor
@Tag(name = "Restaurants", description = "Browse restaurants and manage restaurant profile")
public class RestaurantController {

    private final RestaurantServiceImpl restaurantService;

    @GetMapping
    @Operation(summary = "Browse verified restaurants (public)", description = "Filter by city and/or cuisine type.")
    public ResponseEntity<ApiResponse<PageResponse<RestaurantDTO>>> listRestaurants(
            @RequestParam(required = false) String city,
            @RequestParam(required = false) String cuisineType,
            Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(
                PageResponse.fromPage(restaurantService.listVerifiedRestaurants(city, cuisineType, pageable)), req.getRequestURI()));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get restaurant details (public)")
    public ResponseEntity<ApiResponse<RestaurantDTO>> getRestaurant(@PathVariable UUID id, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(restaurantService.getRestaurant(id), req.getRequestURI()));
    }

    @PostMapping
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Create restaurant", description = "RESTAURANT_OWNER only. Requires admin verification before going live.")
    public ResponseEntity<ApiResponse<RestaurantDTO>> createRestaurant(
            @Valid @RequestBody CreateRestaurantRequest request,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Restaurant created", restaurantService.createRestaurant(owner, request), req.getRequestURI()));
    }

    @PutMapping("/{id}")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Update restaurant", description = "RESTAURANT_OWNER only.")
    public ResponseEntity<ApiResponse<RestaurantDTO>> updateRestaurant(
            @PathVariable UUID id,
            @Valid @RequestBody CreateRestaurantRequest request,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Restaurant updated", restaurantService.updateRestaurant(id, owner, request), req.getRequestURI()));
    }

    @PatchMapping("/{id}/open-status")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Toggle restaurant open/closed status")
    public ResponseEntity<ApiResponse<RestaurantDTO>> setOpenStatus(
            @PathVariable UUID id, @RequestParam boolean isOpen,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Status updated", restaurantService.setOpenStatus(id, owner, isOpen), req.getRequestURI()));
    }

    @PostMapping(value = "/{id}/logo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Upload restaurant logo")
    public ResponseEntity<ApiResponse<RestaurantDTO>> uploadLogo(
            @PathVariable UUID id,
            @RequestParam("file") MultipartFile file,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Logo uploaded", restaurantService.uploadLogo(id, owner, file), req.getRequestURI()));
    }

    @PostMapping(value = "/{id}/cover-image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Upload restaurant cover image")
    public ResponseEntity<ApiResponse<RestaurantDTO>> uploadCoverImage(
            @PathVariable UUID id,
            @RequestParam("file") MultipartFile file,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Cover image uploaded", restaurantService.uploadCoverImage(id, owner, file), req.getRequestURI()));
    }
}
