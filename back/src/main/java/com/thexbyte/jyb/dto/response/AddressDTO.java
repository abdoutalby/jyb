package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.Address;
import lombok.*;

import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class AddressDTO {

    private UUID id;
    private String label;
    private String street;
    private String city;
    private String postalCode;
    private Double latitude;
    private Double longitude;
    private Boolean isDefault;

    public static AddressDTO fromAddress(Address a) {
        return AddressDTO.builder()
                .id(a.getId())
                .label(a.getLabel())
                .street(a.getStreet())
                .city(a.getCity())
                .postalCode(a.getPostalCode())
                .latitude(a.getLatitude())
                .longitude(a.getLongitude())
                .isDefault(a.getIsDefault())
                .build();
    }
}
