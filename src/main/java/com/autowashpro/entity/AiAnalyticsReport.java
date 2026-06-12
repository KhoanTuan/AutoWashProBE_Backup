package com.autowashpro.entity;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Stores a daily AI-generated analytics report including average satisfaction
 * scores, churn prediction counts, and business recommendations.
 */
@Entity
@Table(name = "ai_analytics_report")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AiAnalyticsReport {

    @Id
    @Column(name = "report_id")
    private Long reportId;

    @Column(name = "report_date", unique = true, nullable = false)
    private LocalDate reportDate;

    @Column(name = "avg_satisfaction_score", precision = 3, scale = 2)
    private BigDecimal avgSatisfactionScore;

    @Builder.Default
    @Column(name = "churn_prediction_count", nullable = false)
    private Integer churnPredictionCount = 0;

    @Column(name = "ai_business_recommendation", columnDefinition = "TEXT")
    private String aiBusinessRecommendation;
}
