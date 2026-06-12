package com.autowashpro.entity;

import com.autowashpro.entity.enums.SentimentLabel;
import jakarta.persistence.*;
import lombok.*;

/**
 * Stores customer feedback for a completed booking, including a star
 * rating, free-text comments, and an AI-derived sentiment label.
 */
@Entity
@Table(name = "feedback")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Feedback {

    @Id
    @Column(name = "feedback_id")
    private Long feedbackId;

    @Column(name = "rating_stars", nullable = false)
    private Integer ratingStars;

    @Column(name = "comments", columnDefinition = "TEXT")
    private String comments;

    @Enumerated(EnumType.STRING)
    @Column(name = "sentiment_label", length = 20)
    private SentimentLabel sentimentLabel;

    // ── Relationships ────────────────────────────────────────────────

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id", nullable = false, unique = true)
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id", nullable = false)
    private Customer customer;
}
