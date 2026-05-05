package com.thexbyte.jyb.entity;

public enum OrderStatus {
    PENDING,    // Order placed, awaiting restaurant confirmation
    CONFIRMED,  // Restaurant confirmed the order
    PREPARING,  // Restaurant is preparing the food
    READY,      // Food is ready, awaiting driver pickup
    ACCEPTED,   // Driver has accepted the order
    PICKED_UP,  // Driver has picked up the order
    DELIVERED,  // Order delivered to customer
    CANCELLED   // Order cancelled (by customer or admin)
}
