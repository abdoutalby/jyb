package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.MenuItem;
import lombok.*;

import java.math.BigDecimal;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class MenuItemDTO {

    private UUID id;
    private Long categoryId;
    private String categoryName;
    private String name;
    private String description;
    private BigDecimal price;
    private String imageUrl;
    private Boolean isAvailable;
    private Integer preparationTimeMinutes;

    public static MenuItemDTO fromMenuItem(MenuItem m) {
        return MenuItemDTO.builder()
                .id(m.getId())
                .categoryId(m.getCategory().getId())
                .categoryName(m.getCategory().getName())
                .name(m.getName())
                .description(m.getDescription())
                .price(m.getPrice())
                .imageUrl(m.getImageUrl())
                .isAvailable(m.getIsAvailable())
                .preparationTimeMinutes(m.getPreparationTimeMinutes())
                .build();
    }
}
