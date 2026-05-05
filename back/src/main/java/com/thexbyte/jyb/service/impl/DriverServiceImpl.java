package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.response.DriverProfileDTO;
import com.thexbyte.jyb.dto.response.OrderDTO;
import com.thexbyte.jyb.entity.*;
import com.thexbyte.jyb.exception.ResourceNotFoundException;
import com.thexbyte.jyb.repository.DeliveryDriverProfileRepository;
import com.thexbyte.jyb.repository.OrderRepository;
import com.thexbyte.jyb.repository.UserRepository;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class DriverServiceImpl {

    private final DeliveryDriverProfileRepository driverProfileRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public DriverProfileDTO getProfile(User user) {
        DeliveryDriverProfile profile = driverProfileRepository.findByUser(user)
                .orElseThrow(() -> new ResourceNotFoundException("Driver profile not found"));
        
        DriverProfileDTO dto = DriverProfileDTO.fromProfile(profile);
        
        java.time.LocalDateTime todayStart = java.time.LocalDateTime.now().with(java.time.LocalTime.MIN);
        java.time.LocalDateTime weeklyStart = java.time.LocalDateTime.now().minusDays(7).with(java.time.LocalTime.MIN);
        
        dto.setStats(
            orderRepository.sumTotalEarningsByDriver(profile),
            orderRepository.countDeliveredByDriverSince(profile, todayStart),
            orderRepository.sumEarningsByDriverSince(profile, todayStart),
            orderRepository.countDeliveredByDriverSince(profile, weeklyStart),
            orderRepository.sumEarningsByDriverSince(profile, weeklyStart)
        );
        
        return dto;
    }

    @Transactional
    public DriverProfileDTO updateAvailability(User user, boolean isAvailable) {
        DeliveryDriverProfile profile = driverProfileRepository.findByUser(user)
                .orElseThrow(() -> new ResourceNotFoundException("Driver profile not found"));
        profile.setIsAvailable(isAvailable);
        return DriverProfileDTO.fromProfile(driverProfileRepository.save(profile));
    }

    @Transactional
    public DriverProfileDTO updateLocation(User user, Double latitude, Double longitude) {
        DeliveryDriverProfile profile = driverProfileRepository.findByUser(user)
                .orElseThrow(() -> new ResourceNotFoundException("Driver profile not found"));
        profile.setCurrentLatitude(latitude);
        profile.setCurrentLongitude(longitude);
        return DriverProfileDTO.fromProfile(driverProfileRepository.save(profile));
    }

    @Transactional(readOnly = true)
    public Page<OrderDTO> getMyOrders(User user, Pageable pageable) {
        DeliveryDriverProfile profile = driverProfileRepository.findByUser(user)
                .orElseThrow(() -> new ResourceNotFoundException("Driver profile not found"));
        return orderRepository.findByDriverOrderByCreatedAtDesc(profile, pageable).map(OrderDTO::fromOrder);
    }

    @Transactional(readOnly = true)
    public Page<OrderDTO> getAvailableOrders(Pageable pageable) {
        return orderRepository.findByStatus(OrderStatus.READY, pageable).map(OrderDTO::fromOrder);
    }

    @Transactional
    public OrderDTO claimOrder(User user, java.util.UUID orderId) {
        // We reuse the logic in OrderServiceImpl if possible, but for now we'll do it
        // here
        // Actually, better to inject OrderServiceImpl or just implement it.
        // Since I'm an AI I can just implement it.
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new com.thexbyte.jyb.exception.ResourceNotFoundException("Order not found"));

        if (order.getStatus() != OrderStatus.READY || order.getDriver() != null) {
            throw new com.thexbyte.jyb.exception.BadRequestException("Order is no longer available.");
        }

        DeliveryDriverProfile profile = driverProfileRepository.findByUser(user)
                .orElseThrow(
                        () -> new com.thexbyte.jyb.exception.ResourceNotFoundException("Driver profile not found"));

        order.setDriver(profile);
        order.setStatus(OrderStatus.ACCEPTED);
        return OrderDTO.fromOrder(orderRepository.save(order));
    }

    @Transactional
    public DriverProfileDTO updateProfile(User user, com.thexbyte.jyb.dto.request.DriverProfileUpdateRequest request) {
        DeliveryDriverProfile profile = driverProfileRepository.findByUser(user)
                .orElseThrow(
                        () -> new com.thexbyte.jyb.exception.ResourceNotFoundException("Driver profile not found"));

        User u = profile.getUser();
        if (request.getFullName() != null)
            u.setFullName(request.getFullName());
        if (request.getPhoneNumber() != null)
            u.setPhoneNumber(request.getPhoneNumber());
        if (request.getEmail() != null)
            u.setEmail(request.getEmail());
        userRepository.save(u);

        if (request.getVehicleType() != null)
            profile.setVehicleType(request.getVehicleType());
        if (request.getLicenseNumber() != null)
            profile.setLicenseNumber(request.getLicenseNumber());

        return DriverProfileDTO.fromProfile(driverProfileRepository.save(profile));
    }
}
