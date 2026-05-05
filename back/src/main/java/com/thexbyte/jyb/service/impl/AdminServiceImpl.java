package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.UserDTO;
import com.thexbyte.jyb.dto.response.DriverProfileDTO;
import com.thexbyte.jyb.dto.response.OrderDTO;
import com.thexbyte.jyb.dto.response.RestaurantDTO;
import com.thexbyte.jyb.entity.*;
import com.thexbyte.jyb.exception.ResourceNotFoundException;
import com.thexbyte.jyb.exception.UnauthorizedActionException;
import com.thexbyte.jyb.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AdminServiceImpl {

    private final UserRepository userRepository;
    private final RestaurantRepository restaurantRepository;
    private final OrderRepository orderRepository;
    private final DeliveryDriverProfileRepository driverProfileRepository;

    public Page<UserDTO> listUsers(Pageable pageable) {
        return userRepository.findAll(pageable).map(UserDTO::fromUser);
    }

    public Page<UserDTO> listUsersByRole(Role role, Pageable pageable) {
        return userRepository.findByRole(role, pageable).map(UserDTO::fromUser);
    }

    @Transactional
    public UserDTO suspendUser(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        if (user.getRole() == Role.SUPER_ADMIN) {
            throw new UnauthorizedActionException("Cannot suspend a super admin.");
        }
        user.setStatus(UserStatus.SUSPENDED);
        return UserDTO.fromUser(userRepository.save(user));
    }

    @Transactional
    public UserDTO activateUser(UUID userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        user.setStatus(UserStatus.ACTIVE);
        return UserDTO.fromUser(userRepository.save(user));
    }
  @Transactional(readOnly = true) 
    public Page<RestaurantDTO> listRestaurants(Pageable pageable) {
        return restaurantRepository.findAll(pageable).map(RestaurantDTO::fromRestaurant);
    }

    @Transactional
    public RestaurantDTO verifyRestaurant(UUID restaurantId) {
        Restaurant restaurant = restaurantRepository.findById(restaurantId)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));
        restaurant.setIsVerified(true);
        return RestaurantDTO.fromRestaurant(restaurantRepository.save(restaurant));
    }

    public Page<OrderDTO> listOrders(Pageable pageable) {
        return orderRepository.findAllByOrderByCreatedAtDesc(pageable).map(OrderDTO::fromOrder);
    }

    public Page<OrderDTO> listOrdersByStatus(OrderStatus status, Pageable pageable) {
        return orderRepository.findByStatus(status, pageable).map(OrderDTO::fromOrder);
    }

    @Transactional
    public OrderDTO assignDriver(UUID orderId, UUID driverId) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));
        DeliveryDriverProfile driver = driverProfileRepository.findById(driverId)
                .orElseThrow(() -> new ResourceNotFoundException("Driver not found"));
        order.setDriver(driver);
        return OrderDTO.fromOrder(orderRepository.save(order));
    }

    public Map<String, Long> getDashboardStats() {
        Map<String, Long> stats = new HashMap<>();
        stats.put("totalUsers", userRepository.count());
        stats.put("totalRestaurants", restaurantRepository.count());
        stats.put("totalOrders", orderRepository.count());
        stats.put("pendingOrders", orderRepository.countByStatus(OrderStatus.PENDING));
        stats.put("deliveredOrders", orderRepository.countByStatus(OrderStatus.DELIVERED));
        return stats;
    }
}
