package com.autowashpro.entity;

import jakarta.persistence.*;
import lombok.*;

/**
 * Tracks which promotions have been assigned to which customers
 * and whether each promotion has already been redeemed.
 */
@Entity
@Table(name = "customer_promotion")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CustomerPromotion {

    @Id
    @Column(name = "cp_id")
    private Long cpId;

    @Builder.Default
    @Column(name = "is_used", nullable = false)
    private Boolean isUsed = false;

    // ── Relationships ────────────────────────────────────────────────

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id", nullable = false)
    private Customer customer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "promotion_id", nullable = false)
    private Promotion promotion;
}
