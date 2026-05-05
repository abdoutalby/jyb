package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.DeliveryDriverProfile;
import com.thexbyte.jyb.entity.VehicleType;
import lombok.*;

import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class DriverProfileDTO {

    private UUID id;
    private UUID userId;
    private String fullName;
    private String email;
    private String phoneNumber;
    private VehicleType vehicleType;
    private String licenseNumber;
    private Boolean isAvailable;
    private Double currentLatitude;
    private Double currentLongitude;
    private Double rating;
    private Integer totalDeliveries;
    private Double totalEarnings;
    private Integer todayDeliveries;
    private Double todayEarnings;
    private Integer weeklyDeliveries;
    private Double weeklyEarnings;
    private String zone;

    public static DriverProfileDTO fromProfile(DeliveryDriverProfile p) {
        return DriverProfileDTO.builder()
                .id(p.getId())
                .userId(p.getUser().getId())
                .fullName(p.getUser().getFullName())
                .email(p.getUser().getEmail())
                .phoneNumber(p.getUser().getPhoneNumber())
                .vehicleType(p.getVehicleType())
                .licenseNumber(p.getLicenseNumber())
                .isAvailable(p.getIsAvailable())
                .currentLatitude(p.getCurrentLatitude())
                .currentLongitude(p.getCurrentLongitude())
                .rating(p.getRating())
                .totalDeliveries(p.getTotalDeliveries())
                .zone(p.getZone())
                .build();
    }

    public void setStats(java.math.BigDecimal totalEarnings, long todayCount, java.math.BigDecimal todayEarnings, long weeklyCount, java.math.BigDecimal weeklyEarnings) {
        this.totalEarnings = totalEarnings != null ? totalEarnings.doubleValue() : 0.0;
        this.todayDeliveries = (int) todayCount;
        this.todayEarnings = todayEarnings != null ? todayEarnings.doubleValue() : 0.0;
        this.weeklyDeliveries = (int) weeklyCount;
        this.weeklyEarnings = weeklyEarnings != null ? weeklyEarnings.doubleValue() : 0.0;
    }
}
