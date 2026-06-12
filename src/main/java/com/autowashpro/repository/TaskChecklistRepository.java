package com.autowashpro.repository;

import com.autowashpro.entity.Booking;
import com.autowashpro.entity.Staff;
import com.autowashpro.entity.TaskChecklist;
import com.autowashpro.entity.enums.TaskStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository for {@link TaskChecklist} entities.
 */
@Repository
public interface TaskChecklistRepository extends JpaRepository<TaskChecklist, Long> {

    List<TaskChecklist> findByBooking(Booking booking);

    List<TaskChecklist> findByTechnician(Staff technician);

    List<TaskChecklist> findByStatus(TaskStatus status);
}
