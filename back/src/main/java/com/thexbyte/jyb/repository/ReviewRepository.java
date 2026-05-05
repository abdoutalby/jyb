package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.DeliveryDriverProfile;
import com.thexbyte.jyb.entity.Restaurant;
import com.thexbyte.jyb.entity.Review;
import com.thexbyte.jyb.entity.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface ReviewRepository extends JpaRepository<Review, UUID> {
    Page<Review> findByRestaurantOrderByCreatedAtDesc(Restaurant restaurant, Pageable pageable);
    Page<Review> findByDriverOrderByCreatedAtDesc(DeliveryDriverProfile driver, Pageable pageable);
    Page<Review> findByCustomerOrderByCreatedAtDesc(User customer, Pageable pageable);
    Optional<Review> findByOrderId(UUID orderId);
    boolean existsByOrderId(UUID orderId);
}
