package com.thexbyte.jyb.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "order_items")
public class OrderItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "menu_item_id")
    private MenuItem menuItem;

    @Column(nullable = false)
    private Integer quantity;

    // Price snapshot at order time
    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal unitPrice;

    // Name snapshot at order time
    @Column(nullable = false)
    private String itemName;

    @Column(length = 500)
    private String specialRequests;
}
