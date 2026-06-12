package com.autowashpro.repository;

import com.autowashpro.entity.WashService;
import com.autowashpro.entity.enums.ServiceItemType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Spring Data JPA repository for {@link WashService} entities.
 */
@Repository
public interface WashServiceRepository extends JpaRepository<WashService, Integer> {

    List<WashService> findByItemType(ServiceItemType itemType);
}
