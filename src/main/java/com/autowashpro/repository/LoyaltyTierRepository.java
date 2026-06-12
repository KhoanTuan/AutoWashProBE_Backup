package com.autowashpro.repository;

import com.autowashpro.entity.LoyaltyTier;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link LoyaltyTier} entities.
 */
@Repository
public interface LoyaltyTierRepository extends JpaRepository<LoyaltyTier, Integer> {

    Optional<LoyaltyTier> findByTierName(String tierName);

    List<LoyaltyTier> findAllByOrderByMinSpendAsc();
}
