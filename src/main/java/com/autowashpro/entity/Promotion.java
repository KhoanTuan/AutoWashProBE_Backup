package com.autowashpro.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * Represents a promotional discount code targeted at a specific loyalty tier.
 * Each promotion can be distributed to multiple customers via {@link CustomerPromotion}.
 */
@Entity
@Table(name = "promotion")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Promotion {

    @Id
    @Column(name = "promotion_id")
    private Integer promotionId;

    @Column(name = "promo_code", unique = true, nullable = false, length = 50)
    private String promoCode;

    @Column(name = "discount_value", nullable = false, precision = 12, scale = 2)
    private BigDecimal discountValue;

    // ── Relationships ────────────────────────────────────────────────

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "target_tier_id", nullable = false)
    private LoyaltyTier targetTier;

    @OneToMany(mappedBy = "promotion")
    @Builder.Default
    private List<CustomerPromotion> customerPromotions = new ArrayList<>();
}
