package com.thexbyte.jyb.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CreateCategoryRequest {

    @NotNull(message = "Restaurant ID is required")
    private java.util.UUID restaurantId;

    @NotBlank(message = "Category name is required")
    private String name;

    private String description;
    private Integer displayOrder;
}
