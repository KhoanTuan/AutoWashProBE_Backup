package com.autowashpro.repository;

import com.autowashpro.entity.FinancialLedger;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link FinancialLedger} entities.
 */
@Repository
public interface FinancialLedgerRepository extends JpaRepository<FinancialLedger, Long> {

    Optional<FinancialLedger> findByEntryDate(LocalDate entryDate);

    List<FinancialLedger> findByEntryDateBetween(LocalDate startDate, LocalDate endDate);
}
