package com.thexbyte.jyb.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class CreateAddressRequest {

    @NotBlank(message = "Label is required (e.g. Home, Work)")
    private String label;

    @NotBlank(message = "Street is required")
    private String street;

    @NotBlank(message = "City is required")
    private String city;

    private String postalCode;
    private Double latitude;
    private Double longitude;
    private Boolean isDefault = false;
}
