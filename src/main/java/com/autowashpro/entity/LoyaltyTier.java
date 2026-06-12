package com.autowashpro.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * Represents a loyalty-program tier that determines benefits such as
 * point multipliers and advanced booking windows for customers.
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "loyalty_tier")
public class LoyaltyTier {

    @Id
    @Column(name = "tier_id")
    private Integer tierId;

    @Column(name = "tier_name", unique = true, nullable = false, length = 20)
    private String tierName;

    @Column(name = "min_spend", nullable = false, precision = 12, scale = 2)
    private BigDecimal minSpend;

    @Column(name = "tier_multiplier", nullable = false, precision = 3, scale = 2)
    private BigDecimal tierMultiplier;

    @Column(name = "booking_window_days", nullable = false)
    private Integer bookingWindowDays;

    // ── Relationships ────────────────────────────────────────────────

    @OneToMany(mappedBy = "loyaltyTier")
    @Builder.Default
    private List<Customer> customers = new ArrayList<>();

    @OneToMany(mappedBy = "targetTier")
    @Builder.Default
    private List<Promotion> promotions = new ArrayList<>();
}
