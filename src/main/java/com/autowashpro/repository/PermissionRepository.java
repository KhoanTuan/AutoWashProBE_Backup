package com.autowashpro.repository;

import com.autowashpro.entity.Permission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Permission} entities.
 */
@Repository
public interface PermissionRepository extends JpaRepository<Permission, Integer> {

    /**
     * Finds a permission by its unique code.
     *
     * @param permissionCode the permission code to search for (e.g., "BOOKING_CREATE")
     * @return an Optional containing the permission if found
     */
    Optional<Permission> findByPermissionCode(String permissionCode);
}
