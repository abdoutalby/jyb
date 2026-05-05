package com.thexbyte.jyb.entity;

public enum UserStatus {
    ACTIVE,     // Can use the platform
    INACTIVE,   // Registered but pending admin verification (drivers, restaurant owners)
    SUSPENDED   // Banned by admin
}
