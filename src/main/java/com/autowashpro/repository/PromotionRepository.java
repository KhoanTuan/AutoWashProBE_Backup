package com.autowashpro.repository;

import com.autowashpro.entity.LoyaltyTier;
import com.autowashpro.entity.Promotion;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Promotion} entities.
 */
@Repository
public interface PromotionRepository extends JpaRepository<Promotion, Integer> {

    Optional<Promotion> findByPromoCode(String promoCode);

    List<Promotion> findByTargetTier(LoyaltyTier targetTier);
}
