package com.thexbyte.jyb.dto;

import lombok.Getter;

@Getter
public enum ErrorCode {

    // Authentication & Authorization
    AUTH_ERROR("AUTH_ERROR", "Authentication failed"),
    INVALID_CREDENTIALS("INVALID_CREDENTIALS", "Invalid email or password"),
    TOKEN_EXPIRED("TOKEN_EXPIRED", "Authentication token has expired"),
    TOKEN_INVALID("TOKEN_INVALID", "Invalid authentication token"),
    ACCOUNT_DISABLED("ACCOUNT_DISABLED", "Account is disabled"),
    ACCOUNT_LOCKED("ACCOUNT_LOCKED", "Account is locked"),
    ACCESS_DENIED("ACCESS_DENIED", "Access denied - insufficient permissions"),
    UNAUTHORIZED_ACTION("UNAUTHORIZED_ACTION", "You are not allowed to perform this action"),

    // Validation Errors
    VALIDATION_ERROR("VALIDATION_ERROR", "Validation failed"),
    INVALID_INPUT("INVALID_INPUT", "Invalid input provided"),
    MISSING_REQUIRED_FIELD("MISSING_REQUIRED_FIELD", "Required field is missing"),

    // Resource Errors
    RESOURCE_NOT_FOUND("RESOURCE_NOT_FOUND", "Requested resource not found"),
    USER_NOT_FOUND("USER_NOT_FOUND", "User not found"),
    RESTAURANT_NOT_FOUND("RESTAURANT_NOT_FOUND", "Restaurant not found"),
    MENU_ITEM_NOT_FOUND("MENU_ITEM_NOT_FOUND", "Menu item not found"),
    CATEGORY_NOT_FOUND("CATEGORY_NOT_FOUND", "Category not found"),
    ORDER_NOT_FOUND("ORDER_NOT_FOUND", "Order not found"),
    ADDRESS_NOT_FOUND("ADDRESS_NOT_FOUND", "Address not found"),
    REVIEW_NOT_FOUND("REVIEW_NOT_FOUND", "Review not found"),
    DRIVER_NOT_FOUND("DRIVER_NOT_FOUND", "Driver not found"),

    // Business Logic Errors
    CONFLICT("CONFLICT", "Resource conflict occurred"),
    DUPLICATE_EMAIL("DUPLICATE_EMAIL", "Email already exists"),
    DUPLICATE_RESOURCE("DUPLICATE_RESOURCE", "Resource already exists"),
    ALREADY_EXISTS("ALREADY_EXISTS", "Resource already exists"),
    INVALID_STATE("INVALID_STATE", "Invalid state for this operation"),
    INVALID_ORDER_STATUS("INVALID_ORDER_STATUS", "Invalid order status transition"),
    DRIVER_NOT_AVAILABLE("DRIVER_NOT_AVAILABLE", "Driver is not available"),
    RESTAURANT_CLOSED("RESTAURANT_CLOSED", "Restaurant is currently closed"),
    ITEM_UNAVAILABLE("ITEM_UNAVAILABLE", "One or more menu items are unavailable"),
    ORDER_ALREADY_REVIEWED("ORDER_ALREADY_REVIEWED", "This order has already been reviewed"),

    // Server Errors
    INTERNAL_ERROR("INTERNAL_ERROR", "Internal server error"),
    SERVICE_UNAVAILABLE("SERVICE_UNAVAILABLE", "Service temporarily unavailable"),
    DATABASE_ERROR("DATABASE_ERROR", "Database operation failed");

    private final String code;
    private final String defaultMessage;

    ErrorCode(String code, String defaultMessage) {
        this.code = code;
        this.defaultMessage = defaultMessage;
    }
}
