package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.OrderItem;
import lombok.*;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class OrderItemDTO {

    private Long id;
    private String itemName;
    private Integer quantity;
    private BigDecimal unitPrice;
    private BigDecimal lineTotal;
    private String specialRequests;

    public static OrderItemDTO fromOrderItem(OrderItem oi) {
        return OrderItemDTO.builder()
                .id(oi.getId())
                .itemName(oi.getItemName())
                .quantity(oi.getQuantity())
                .unitPrice(oi.getUnitPrice())
                .lineTotal(oi.getUnitPrice().multiply(BigDecimal.valueOf(oi.getQuantity())))
                .specialRequests(oi.getSpecialRequests())
                .build();
    }
}
