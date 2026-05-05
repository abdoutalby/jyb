package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.request.PlaceOrderRequest;
import com.thexbyte.jyb.dto.request.UpdateOrderStatusRequest;
import com.thexbyte.jyb.dto.response.OrderDTO;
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

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class OrderServiceImpl {

    private final OrderRepository orderRepository;
    private final RestaurantRepository restaurantRepository;
    private final MenuItemRepository menuItemRepository;
    private final AddressRepository addressRepository;
    private final DeliveryDriverProfileRepository driverProfileRepository;

    @Transactional
    public OrderDTO placeOrder(User customer, PlaceOrderRequest request) {
        Restaurant restaurant = restaurantRepository.findById(request.getRestaurantId())
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));

        if (!restaurant.getIsVerified()) {
            throw new BadRequestException("This restaurant is not verified yet.");
        }
        if (!restaurant.getIsOpen()) {
            throw new BadRequestException("Restaurant is currently closed.");
        }

        // Build order items and calculate subtotal
        List<OrderItem> orderItems = new ArrayList<>();
        BigDecimal subtotal = BigDecimal.ZERO;

        for (var itemRequest : request.getItems()) {
            MenuItem menuItem = menuItemRepository.findById(itemRequest.getMenuItemId())
                    .orElseThrow(() -> new ResourceNotFoundException("Menu item not found: " + itemRequest.getMenuItemId()));
            if (!menuItem.getIsAvailable()) {
                throw new BadRequestException("Menu item is currently unavailable: " + menuItem.getName());
            }
            if (!menuItem.getRestaurant().getId().equals(restaurant.getId())) {
                throw new BadRequestException("Menu item does not belong to this restaurant.");
            }

            BigDecimal lineTotal = menuItem.getPrice().multiply(BigDecimal.valueOf(itemRequest.getQuantity()));
            subtotal = subtotal.add(lineTotal);

            OrderItem orderItem = OrderItem.builder()
                    .menuItem(menuItem)
                    .quantity(itemRequest.getQuantity())
                    .unitPrice(menuItem.getPrice())
                    .itemName(menuItem.getName())
                    .specialRequests(itemRequest.getSpecialRequests())
                    .build();
            orderItems.add(orderItem);
        }

        // Resolve delivery address
        String street, city, postalCode;
        Double lat = null, lng = null;

        if (request.getAddressId() != null) {
            Address address = addressRepository.findById(request.getAddressId())
                    .orElseThrow(() -> new ResourceNotFoundException("Address not found"));
            if (!address.getUser().getId().equals(customer.getId())) {
                throw new UnauthorizedActionException("This address does not belong to you.");
            }
            street = address.getStreet();
            city = address.getCity();
            postalCode = address.getPostalCode();
            lat = address.getLatitude();
            lng = address.getLongitude();
        } else if (request.getDeliveryStreet() != null) {
            street = request.getDeliveryStreet();
            city = request.getDeliveryCity();
            postalCode = request.getDeliveryPostalCode();
            lat = request.getDeliveryLatitude();
            lng = request.getDeliveryLongitude();
        } else {
            throw new BadRequestException("Delivery address is required. Provide an addressId or inline address.");
        }

        BigDecimal deliveryFee = BigDecimal.valueOf(2.50);
        BigDecimal total = subtotal.add(deliveryFee);

        Order order = Order.builder()
                .customer(customer)
                .restaurant(restaurant)
                .deliveryStreet(street)
                .deliveryCity(city)
                .deliveryPostalCode(postalCode)
                .deliveryLatitude(lat)
                .deliveryLongitude(lng)
                .subtotal(subtotal)
                .deliveryFee(deliveryFee)
                .total(total)
                .specialInstructions(request.getSpecialInstructions())
                .estimatedDeliveryAt(LocalDateTime.now().plusMinutes(45))
                .build();

        Order savedOrder = orderRepository.save(order);

        // Link order to items
        for (OrderItem item : orderItems) {
            item.setOrder(savedOrder);
        }
        savedOrder.setItems(orderItems);
        return OrderDTO.fromOrder(orderRepository.save(savedOrder));
    }

    public OrderDTO getOrder(UUID orderId, User requester) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        // Access control: customer, restaurant owner, assigned driver, or admin
        boolean isAdmin = requester.getRole() == Role.ADMIN || requester.getRole() == Role.SUPER_ADMIN;
        boolean isCustomer = order.getCustomer().getId().equals(requester.getId());
        boolean isOwner = order.getRestaurant().getOwner().getId().equals(requester.getId());
        boolean isDriver = order.getDriver() != null &&
                order.getDriver().getUser().getId().equals(requester.getId());

        if (!isAdmin && !isCustomer && !isOwner && !isDriver) {
            throw new UnauthorizedActionException("You do not have access to this order.");
        }
        return OrderDTO.fromOrder(order);
    }

    @Transactional(readOnly = true)
    public Page<OrderDTO> listMyOrders(User customer, Pageable pageable) {
        return orderRepository.findByCustomerOrderByCreatedAtDesc(customer, pageable).map(OrderDTO::fromOrder);
    }
    @Transactional(readOnly = true)
    public Page<OrderDTO> listRestaurantOrders(UUID restaurantId, User owner, Pageable pageable) {
        Restaurant restaurant = restaurantRepository.findById(restaurantId)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));
        if (!restaurant.getOwner().getId().equals(owner.getId())) {
            throw new UnauthorizedActionException("You do not own this restaurant.");
        }
        return orderRepository.findByRestaurantOrderByCreatedAtDesc(restaurant, pageable).map(OrderDTO::fromOrder);
    }

    @Transactional(readOnly = true)
    public Page<OrderDTO> listAvailableOrders(Pageable pageable) {
        return orderRepository.findByStatus(OrderStatus.READY, pageable).map(OrderDTO::fromOrder);
    }

    @Transactional
    public OrderDTO updateOrderStatus(UUID orderId, User requester, UpdateOrderStatusRequest request) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        OrderStatus newStatus = request.getStatus();
        OrderStatus currentStatus = order.getStatus();

        validateStatusTransition(currentStatus, newStatus, requester, order);

        order.setStatus(newStatus);
        if (newStatus == OrderStatus.DELIVERED) {
            order.setDeliveredAt(LocalDateTime.now());
        }
        return OrderDTO.fromOrder(orderRepository.save(order));
    }
    
    @Transactional
    public OrderDTO claimOrder(UUID orderId, User user) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        if (order.getStatus() != OrderStatus.READY) {
            throw new BadRequestException("This order is not ready for pickup or already claimed.");
        }
        if (order.getDriver() != null) {
            throw new BadRequestException("This order already has a driver assigned.");
        }

        DeliveryDriverProfile driverProfile = driverProfileRepository.findByUser(user)
                .orElseThrow(() -> new ResourceNotFoundException("Driver profile not found"));

        if (!driverProfile.getIsAvailable()) {
            throw new BadRequestException("You must be available to claim orders.");
        }

        order.setDriver(driverProfile);
        order.setStatus(OrderStatus.ACCEPTED);
        
        return OrderDTO.fromOrder(orderRepository.save(order));
    }

    @Transactional
    public void cancelOrder(UUID orderId, User customer) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Order not found"));

        boolean isAdmin = customer.getRole() == Role.ADMIN || customer.getRole() == Role.SUPER_ADMIN;
        boolean isOwner = order.getCustomer().getId().equals(customer.getId());

        if (!isAdmin && !isOwner) {
            throw new UnauthorizedActionException("You cannot cancel this order.");
        }
        if (order.getStatus() != OrderStatus.PENDING && order.getStatus() != OrderStatus.CONFIRMED && !isAdmin) {
            throw new BadRequestException("You can only cancel a pending or confirmed order.");
        }
        order.setStatus(OrderStatus.CANCELLED);
        orderRepository.save(order);
    }

    @Transactional
    private void validateStatusTransition(OrderStatus current, OrderStatus next, User requester, Order order) {
        boolean isAdmin = requester.getRole() == Role.ADMIN || requester.getRole() == Role.SUPER_ADMIN;
        boolean isRestaurantOwner = order.getRestaurant().getOwner().getId().equals(requester.getId());
        boolean isDriver = order.getDriver() != null &&
                order.getDriver().getUser().getId().equals(requester.getId());

        switch (next) {
            case CONFIRMED, PREPARING, READY -> {
                if (!isRestaurantOwner && !isAdmin)
                    throw new UnauthorizedActionException("Only the restaurant can update to: " + next);
            }
            case PICKED_UP, DELIVERED -> {
                if (!isDriver && !isAdmin)
                    throw new UnauthorizedActionException("Only the assigned driver can update to: " + next);
            }
            case CANCELLED -> {
                if (!isAdmin)
                    throw new UnauthorizedActionException("Use the cancel endpoint to cancel an order.");
            }
            default -> throw new BadRequestException("Invalid status transition.");
        }
    }
}
