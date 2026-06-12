package com.autowashpro.repository;

import com.autowashpro.entity.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Role} entities.
 */
@Repository
public interface RoleRepository extends JpaRepository<Role, Integer> {

    /**
     * Finds a role by its unique name.
     *
     * @param roleName the role name to search for
     * @return an Optional containing the role if found
     */
    Optional<Role> findByRoleName(String roleName);
}
