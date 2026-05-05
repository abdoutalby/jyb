package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.DeliveryDriverProfile;
import com.thexbyte.jyb.entity.Order;
import com.thexbyte.jyb.entity.OrderStatus;
import com.thexbyte.jyb.entity.Restaurant;
import com.thexbyte.jyb.entity.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface OrderRepository extends JpaRepository<Order, UUID> {
    Page<Order> findByCustomerOrderByCreatedAtDesc(User customer, Pageable pageable);
    Page<Order> findByRestaurantOrderByCreatedAtDesc(Restaurant restaurant, Pageable pageable);
    Page<Order> findByRestaurantAndStatusOrderByCreatedAtDesc(Restaurant restaurant, OrderStatus status, Pageable pageable);
    Page<Order> findByDriverOrderByCreatedAtDesc(DeliveryDriverProfile driver, Pageable pageable);
    Page<Order> findByStatus(OrderStatus status, Pageable pageable);
    Page<Order> findAllByOrderByCreatedAtDesc(Pageable pageable);
    long countByStatus(OrderStatus status);
    long countByCustomer(User customer);
    long countByRestaurant(Restaurant restaurant);

    @org.springframework.data.jpa.repository.Query("SELECT COUNT(o) FROM Order o WHERE o.driver = :driver AND o.status = 'DELIVERED' AND o.deliveredAt >= :since")
    long countDeliveredByDriverSince(DeliveryDriverProfile driver, java.time.LocalDateTime since);

    @org.springframework.data.jpa.repository.Query("SELECT SUM(o.deliveryFee) FROM Order o WHERE o.driver = :driver AND o.status = 'DELIVERED' AND o.deliveredAt >= :since")
    java.math.BigDecimal sumEarningsByDriverSince(DeliveryDriverProfile driver, java.time.LocalDateTime since);

    @org.springframework.data.jpa.repository.Query("SELECT SUM(o.deliveryFee) FROM Order o WHERE o.driver = :driver AND o.status = 'DELIVERED'")
    java.math.BigDecimal sumTotalEarningsByDriver(DeliveryDriverProfile driver);
}
