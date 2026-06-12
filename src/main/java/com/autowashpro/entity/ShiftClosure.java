package com.autowashpro.entity;

import com.autowashpro.entity.enums.ShiftStatus;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * Records a cashier shift period and its cash reconciliation data.
 * Used for end-of-shift financial auditing.
 */
@Entity
@Table(name = "shift_closure")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ShiftClosure {

    @Id
    @Column(name = "shift_id")
    private Long shiftId;

    @Column(name = "start_time", nullable = false)
    private LocalDateTime startTime;

    @Column(name = "end_time")
    private LocalDateTime endTime;

    @Builder.Default
    @Column(name = "system_cash_expected", nullable = false, precision = 12, scale = 2)
    private BigDecimal systemCashExpected = BigDecimal.ZERO;

    @Column(name = "actual_cash_counted", precision = 12, scale = 2)
    private BigDecimal actualCashCounted;

    @Column(name = "discrepancy_amount", precision = 12, scale = 2)
    private BigDecimal discrepancyAmount;

    @Builder.Default
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    private ShiftStatus status = ShiftStatus.OPEN;

    // ── Relationships ────────────────────────────────────────────────

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "cashier_id", nullable = false)
    private Staff cashier;
}
