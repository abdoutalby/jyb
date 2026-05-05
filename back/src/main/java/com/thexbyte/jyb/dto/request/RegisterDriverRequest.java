package com.thexbyte.jyb.dto.request;

import com.thexbyte.jyb.entity.VehicleType;
import jakarta.validation.constraints.*;
import lombok.Data;

@Data
public class RegisterDriverRequest {

    @Email(message = "Invalid email format")
    @NotBlank(message = "Email is required")
    private String email;

    @NotBlank(message = "Password is required")
    @Size(min = 8, message = "Password must be at least 8 characters")
    private String password;

    @NotBlank(message = "Full name is required")
    private String fullName;

    @NotBlank(message = "Phone number is required")
    private String phoneNumber;

    @NotNull(message = "Vehicle type is required")
    private VehicleType vehicleType;

    @NotBlank(message = "License number is required")
    private String licenseNumber;

    private String zone;
}
