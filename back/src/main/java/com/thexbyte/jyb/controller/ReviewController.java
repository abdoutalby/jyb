package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.request.CreateReviewRequest;
import com.thexbyte.jyb.dto.response.ReviewDTO;
import com.thexbyte.jyb.dto.response.PageResponse;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.service.impl.ReviewServiceImpl;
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
@RequestMapping("/api/reviews")
@RequiredArgsConstructor
@Tag(name = "Reviews", description = "Leave and read reviews for restaurants and drivers")
public class ReviewController {

    private final ReviewServiceImpl reviewService;

    @PostMapping
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Submit a review (CUSTOMER only, after delivery)")
    public ResponseEntity<ApiResponse<ReviewDTO>> createReview(
            @Valid @RequestBody CreateReviewRequest request,
            @AuthenticationPrincipal User customer, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Review submitted", reviewService.createReview(customer, request), req.getRequestURI()));
    }

    @GetMapping("/restaurant/{restaurantId}")
    @Operation(summary = "Get restaurant reviews (public)")
    public ResponseEntity<ApiResponse<PageResponse<ReviewDTO>>> getRestaurantReviews(
            @PathVariable UUID restaurantId, Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(reviewService.getRestaurantReviews(restaurantId, pageable)), req.getRequestURI()));
    }

    @GetMapping("/driver/{driverId}")
    @Operation(summary = "Get driver reviews (public)")
    public ResponseEntity<ApiResponse<PageResponse<ReviewDTO>>> getDriverReviews(
            @PathVariable UUID driverId, Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(reviewService.getDriverReviews(driverId, pageable)), req.getRequestURI()));
    }

    @GetMapping("/my")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Get my reviews (customer)")
    public ResponseEntity<ApiResponse<PageResponse<ReviewDTO>>> getMyReviews(
            @AuthenticationPrincipal User customer, Pageable pageable, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(PageResponse.fromPage(reviewService.getMyReviews(customer, pageable)), req.getRequestURI()));
    }
}
