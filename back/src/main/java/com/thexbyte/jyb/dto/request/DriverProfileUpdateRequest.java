package com.thexbyte.jyb.dto.request;

import com.thexbyte.jyb.entity.VehicleType;
import lombok.Data;

@Data
public class DriverProfileUpdateRequest {
    private String fullName;
    private String phoneNumber;
    private String email;
    private VehicleType vehicleType;
    private String licenseNumber;
}
