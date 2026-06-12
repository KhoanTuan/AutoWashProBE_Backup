package com.autowashpro.repository;

import com.autowashpro.entity.Slot;
import com.autowashpro.entity.SlotAvailability;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link SlotAvailability} entities.
 */
@Repository
public interface SlotAvailabilityRepository extends JpaRepository<SlotAvailability, Long> {

    Optional<SlotAvailability> findBySlotAndBookingDate(Slot slot, LocalDate bookingDate);

    List<SlotAvailability> findByExpireAtBefore(LocalDateTime dateTime);
}
