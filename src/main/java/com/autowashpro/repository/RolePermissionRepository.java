package com.autowashpro.repository;

import com.autowashpro.entity.Role;
import com.autowashpro.entity.RolePermission;
import com.autowashpro.entity.id.RolePermissionId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository for {@link RolePermission} join entities.
 */
@Repository
public interface RolePermissionRepository extends JpaRepository<RolePermission, RolePermissionId> {

    /**
     * Finds all permission assignments for a given role.
     *
     * @param role the role to look up permissions for
     * @return a list of role-permission associations
     */
    List<RolePermission> findByRole(Role role);
}
