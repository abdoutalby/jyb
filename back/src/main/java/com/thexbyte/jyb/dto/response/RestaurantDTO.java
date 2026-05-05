package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.Restaurant;
import lombok.*;

import java.time.LocalDateTime;
import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class RestaurantDTO {

    private UUID id;
    private String ownerEmail;
    private String name;
    private String description;
    private String logoUrl;
    private String coverImageUrl;
    private String cuisineType;
    private String address;
    private String city;
    private Double latitude;
    private Double longitude;
    private String openingHours;
    private Boolean isOpen;
    private Boolean isVerified;
    private Double averageRating;
    private Integer totalReviews;
    private LocalDateTime createdAt;

    public static RestaurantDTO fromRestaurant(Restaurant r) {
        return RestaurantDTO.builder()
                .id(r.getId())
                .ownerEmail(r.getOwner().getEmail())
                .name(r.getName())
                .description(r.getDescription())
                .logoUrl(r.getLogoUrl())
                .coverImageUrl(r.getCoverImageUrl())
                .cuisineType(r.getCuisineType())
                .address(r.getAddress())
                .city(r.getCity())
                .latitude(r.getLatitude())
                .longitude(r.getLongitude())
                .openingHours(r.getOpeningHours())
                .isOpen(r.getIsOpen())
                .isVerified(r.getIsVerified())
                .averageRating(r.getAverageRating())
                .totalReviews(r.getTotalReviews())
                .createdAt(r.getCreatedAt())
                .build();
    }
}
