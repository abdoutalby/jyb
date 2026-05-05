package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.request.CreateReviewRequest;
import com.thexbyte.jyb.dto.response.ReviewDTO;
import org.springframework.data.domain.Page;
import com.thexbyte.jyb.entity.*;
import com.thexbyte.jyb.exception.BadRequestException;
import com.thexbyte.jyb.exception.ResourceNotFoundException;
import com.thexbyte.jyb.exception.UnauthorizedActionException;
import com.thexbyte.jyb.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ReviewServiceImpl {

    private final ReviewRepository reviewRepository;
    private final OrderRepository orderRepository;
    private final RestaurantRepository restaurantRepository;
    private final DeliveryDriverProfileRepository driverProfileRepository;

    @Transactional
    public ReviewDTO createReview(User customer, CreateReviewRequest request) {
        // Validate order
        Order order = orderRepository.findById(request.getOrderId())
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (!order.getCustomer().getId().equals(customer.getId())) {
            throw new UnauthorizedActionException("You can only review your own orders.");
        }
        if (order.getStatus() != OrderStatus.DELIVERED) {
            throw new BadRequestException("You can only review a delivered order.");
        }
        if (reviewRepository.existsByOrderId(order.getId())) {
            throw new BadRequestException("You have already reviewed this order.");
        }

        Restaurant restaurant = request.getRestaurantId() != null
                ? restaurantRepository.findById(request.getRestaurantId())
                    .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"))
                : null;

        DeliveryDriverProfile driver = request.getDriverId() != null
                ? driverProfileRepository.findById(request.getDriverId())
                    .orElseThrow(() -> new ResourceNotFoundException("Driver not found"))
                : null;

        Review review = Review.builder()
                .customer(customer)
                .order(order)
                .restaurant(restaurant)
                .driver(driver)
                .rating(request.getRating())
                .comment(request.getComment())
                .build();

        ReviewDTO result = ReviewDTO.fromReview(reviewRepository.save(review));

        // Update restaurant average rating
        if (restaurant != null) {
            updateRestaurantRating(restaurant);
        }
        // Update driver average rating
        if (driver != null) {
            updateDriverRating(driver);
        }

        return result;
    }

    public Page<ReviewDTO> getRestaurantReviews(UUID restaurantId, Pageable pageable) {
        Restaurant restaurant = restaurantRepository.findById(restaurantId)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));
        return reviewRepository.findByRestaurantOrderByCreatedAtDesc(restaurant, pageable)
                .map(ReviewDTO::fromReview);
    }

    public Page<ReviewDTO> getDriverReviews(UUID driverId, Pageable pageable) {
        DeliveryDriverProfile driver = driverProfileRepository.findById(driverId)
                .orElseThrow(() -> new ResourceNotFoundException("Driver not found"));
        return reviewRepository.findByDriverOrderByCreatedAtDesc(driver, pageable)
                .map(ReviewDTO::fromReview);
    }

    public Page<ReviewDTO> getMyReviews(User customer, Pageable pageable) {
        return reviewRepository.findByCustomerOrderByCreatedAtDesc(customer, pageable)
                .map(ReviewDTO::fromReview);
    }

    private void updateRestaurantRating(Restaurant restaurant) {
        var reviews = reviewRepository.findByRestaurantOrderByCreatedAtDesc(restaurant, Pageable.unpaged());
        long count = reviews.getTotalElements();
        double avg = reviews.stream()
                .mapToInt(Review::getRating)
                .average().orElse(0.0);
        restaurantRepository.findById(restaurant.getId()).ifPresent(r -> {
            r.setTotalReviews((int) count);
            r.setAverageRating(avg);
            restaurantRepository.save(r);
        });
    }

    private void updateDriverRating(DeliveryDriverProfile driver) {
        var reviews = reviewRepository.findByDriverOrderByCreatedAtDesc(driver, Pageable.unpaged());
        double avg = reviews.stream()
                .mapToInt(Review::getRating)
                .average().orElse(0.0);
        driverProfileRepository.findById(driver.getId()).ifPresent(d -> {
            d.setRating(avg);
            driverProfileRepository.save(d);
        });
    }
}
