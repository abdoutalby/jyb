package com.thexbyte.jyb.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import lombok.Data;

import java.util.List;
import java.util.UUID;

@Data
public class PlaceOrderRequest {

    @NotNull(message = "Restaurant ID is required")
    private UUID restaurantId;

    @NotNull(message = "Order items are required")
    @Size(min = 1, message = "Order must have at least one item")
    @Valid
    private List<OrderItemRequest> items;

    // Address fields (can supply address ID or inline address)
    private UUID addressId;

    // Or inline address
    private String deliveryStreet;
    private String deliveryCity;
    private String deliveryPostalCode;
    private Double deliveryLatitude;
    private Double deliveryLongitude;

    private String specialInstructions;
}
