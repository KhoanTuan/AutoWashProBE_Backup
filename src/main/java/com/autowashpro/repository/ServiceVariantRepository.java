package com.autowashpro.repository;

import com.autowashpro.entity.ServiceVariant;
import com.autowashpro.entity.WashService;
import com.autowashpro.entity.enums.CarType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link ServiceVariant} entities.
 */
@Repository
public interface ServiceVariantRepository extends JpaRepository<ServiceVariant, Integer> {

    Optional<ServiceVariant> findByWashServiceAndCarType(WashService washService, CarType carType);

    List<ServiceVariant> findByCarType(CarType carType);
}
