package com.autowashpro.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Daily financial summary aggregating cash revenue, online revenue,
 * loyalty point redemption value, and total revenue for a single day.
 */
@Entity
@Table(name = "financial_ledger")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FinancialLedger {

    @Id
    @Column(name = "ledger_id")
    private Long ledgerId;

    @Column(name = "entry_date", unique = true, nullable = false)
    private LocalDate entryDate;

    @Builder.Default
    @Column(name = "cash_revenue", nullable = false, precision = 14, scale = 2)
    private BigDecimal cashRevenue = BigDecimal.ZERO;

    @Builder.Default
    @Column(name = "online_revenue", nullable = false, precision = 14, scale = 2)
    private BigDecimal onlineRevenue = BigDecimal.ZERO;

    @Builder.Default
    @Column(name = "loyalty_redeem_value", nullable = false, precision = 12, scale = 2)
    private BigDecimal loyaltyRedeemValue = BigDecimal.ZERO;

    @Builder.Default
    @Column(name = "total_revenue_day", nullable = false, precision = 14, scale = 2)
    private BigDecimal totalRevenueDay = BigDecimal.ZERO;
}
