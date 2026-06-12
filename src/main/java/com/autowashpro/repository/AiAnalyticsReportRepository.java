package com.autowashpro.repository;

import com.autowashpro.entity.AiAnalyticsReport;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link AiAnalyticsReport} entities.
 */
@Repository
public interface AiAnalyticsReportRepository extends JpaRepository<AiAnalyticsReport, Long> {

    Optional<AiAnalyticsReport> findByReportDate(LocalDate reportDate);

    List<AiAnalyticsReport> findByReportDateBetween(LocalDate startDate, LocalDate endDate);
}
