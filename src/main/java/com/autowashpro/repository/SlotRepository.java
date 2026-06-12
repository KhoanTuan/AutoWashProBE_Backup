package com.autowashpro.repository;

import com.autowashpro.entity.Slot;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository for {@link Slot} entities.
 */
@Repository
public interface SlotRepository extends JpaRepository<Slot, Integer> {

    List<Slot> findAllByOrderByStartTimeAsc();
}
