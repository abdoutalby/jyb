package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.Order;
import com.thexbyte.jyb.entity.OrderStatus;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class OrderDTO {

    private UUID id;
    private UUID customerId;
    private String customerName;
    private UUID restaurantId;
    private String restaurantName;
    private UUID driverId;
    private String driverName;
    private String driverPhone;

    private OrderStatus status;

    // Delivery address
    private String deliveryStreet;
    private String deliveryCity;
    private String deliveryPostalCode;

    private BigDecimal subtotal;
    private BigDecimal deliveryFee;
    private BigDecimal total;
    private Boolean isPaid;

    private String specialInstructions;
    private LocalDateTime estimatedDeliveryAt;
    private LocalDateTime deliveredAt;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    private List<OrderItemDTO> items;

    public static OrderDTO fromOrder(Order o) {
        return OrderDTO.builder()
                .id(o.getId())
                .customerId(o.getCustomer().getId())
                .customerName(o.getCustomer().getFullName())
                .restaurantId(o.getRestaurant().getId())
                .restaurantName(o.getRestaurant().getName())
                .driverId(o.getDriver() != null ? o.getDriver().getId() : null)
                .driverName(o.getDriver() != null ? o.getDriver().getUser().getFullName() : null)
                .driverPhone(o.getDriver() != null ? o.getDriver().getUser().getPhoneNumber() : null)
                .status(o.getStatus())
                .deliveryStreet(o.getDeliveryStreet())
                .deliveryCity(o.getDeliveryCity())
                .deliveryPostalCode(o.getDeliveryPostalCode())
                .subtotal(o.getSubtotal())
                .deliveryFee(o.getDeliveryFee())
                .total(o.getTotal())
                .isPaid(o.getIsPaid())
                .specialInstructions(o.getSpecialInstructions())
                .estimatedDeliveryAt(o.getEstimatedDeliveryAt())
                .deliveredAt(o.getDeliveredAt())
                .createdAt(o.getCreatedAt())
                .updatedAt(o.getUpdatedAt())
                .items(o.getItems().stream().map(OrderItemDTO::fromOrderItem).collect(Collectors.toList()))
                .build();
    }
}
