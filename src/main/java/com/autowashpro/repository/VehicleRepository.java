package com.autowashpro.repository;

import com.autowashpro.entity.Customer;
import com.autowashpro.entity.Vehicle;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Vehicle} entities.
 * Note: soft-deleted vehicles are automatically filtered out by the entity's
 * {@code @SQLRestriction} annotation.
 */
@Repository
public interface VehicleRepository extends JpaRepository<Vehicle, Long> {

    Optional<Vehicle> findByLicensePlate(String licensePlate);

    List<Vehicle> findByCustomer(Customer customer);
}
