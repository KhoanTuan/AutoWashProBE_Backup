package com.autowashpro.repository;

import com.autowashpro.entity.Role;
import com.autowashpro.entity.Staff;
import com.autowashpro.entity.StaffRole;
import com.autowashpro.entity.id.StaffRoleId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository for {@link StaffRole} join entities.
 */
@Repository
public interface StaffRoleRepository extends JpaRepository<StaffRole, StaffRoleId> {

    /**
     * Finds all role assignments for a given staff member.
     *
     * @param staff the staff member
     * @return a list of staff-role associations
     */
    List<StaffRole> findByStaff(Staff staff);

    /**
     * Finds all staff members assigned to a given role.
     *
     * @param role the role
     * @return a list of staff-role associations
     */
    List<StaffRole> findByRole(Role role);
}
