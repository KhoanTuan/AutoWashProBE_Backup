package com.autowashpro.repository;

import com.autowashpro.entity.Staff;
import com.autowashpro.entity.enums.StaffStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Staff} entities.
 */
@Repository
public interface StaffRepository extends JpaRepository<Staff, Long> {

    /**
     * Finds a staff member by their unique username.
     *
     * @param username the username to search for
     * @return an Optional containing the staff member if found
     */
    Optional<Staff> findByUsername(String username);

    /**
     * Finds all staff members with the given status.
     *
     * @param status the staff status to filter by
     * @return a list of staff members matching the status
     */
    List<Staff> findByStatus(StaffStatus status);
}
