package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.Review;
import lombok.*;

import java.time.LocalDateTime;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class ReviewDTO {

    private UUID id;
    private UUID orderId;
    private String customerName;
    private UUID restaurantId;
    private String restaurantName;
    private UUID driverId;
    private String driverName;
    private Integer rating;
    private String comment;
    private LocalDateTime createdAt;

    public static ReviewDTO fromReview(Review r) {
        return ReviewDTO.builder()
                .id(r.getId())
                .orderId(r.getOrder() != null ? r.getOrder().getId() : null)
                .customerName(r.getCustomer().getFullName())
                .restaurantId(r.getRestaurant() != null ? r.getRestaurant().getId() : null)
                .restaurantName(r.getRestaurant() != null ? r.getRestaurant().getName() : null)
                .driverId(r.getDriver() != null ? r.getDriver().getId() : null)
                .driverName(r.getDriver() != null ? r.getDriver().getUser().getFullName() : null)
                .rating(r.getRating())
                .comment(r.getComment())
                .createdAt(r.getCreatedAt())
                .build();
    }
}
