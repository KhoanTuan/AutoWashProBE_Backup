package com.autowashpro.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Tracks per-date availability for a given {@link Slot}.
 * {@code lockedCapacity} represents the number of tentatively reserved spots
 * that expire at {@code expireAt} if not confirmed.
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "slot_availability")
public class SlotAvailability {

    @Id
    @Column(name = "id")
    private Long id;

    @Column(name = "booking_date", nullable = false)
    private LocalDate bookingDate;

    @Builder.Default
    @Column(name = "locked_capacity", nullable = false)
    private Integer lockedCapacity = 0;

    @Column(name = "expire_at", nullable = false)
    private LocalDateTime expireAt;

    // ── Relationships ────────────────────────────────────────────────

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "slot_id", nullable = false)
    private Slot slot;
}
