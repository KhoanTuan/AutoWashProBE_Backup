package com.autowashpro.repository;

import com.autowashpro.entity.ShiftClosure;
import com.autowashpro.entity.Staff;
import com.autowashpro.entity.enums.ShiftStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link ShiftClosure} entities.
 */
@Repository
public interface ShiftClosureRepository extends JpaRepository<ShiftClosure, Long> {

    List<ShiftClosure> findByCashier(Staff cashier);

    List<ShiftClosure> findByStatus(ShiftStatus status);

    Optional<ShiftClosure> findByCashierAndStatus(Staff cashier, ShiftStatus status);

    @Query("SELECT sc FROM ShiftClosure sc WHERE sc.cashier.staffId = :cashierId AND sc.status = 'OPEN'")
    Optional<ShiftClosure> findOpenShiftByCashier(@Param("cashierId") Long cashierId);
}
