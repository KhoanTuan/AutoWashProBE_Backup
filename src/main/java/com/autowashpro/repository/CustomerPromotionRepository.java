package com.autowashpro.repository;

import com.autowashpro.entity.Customer;
import com.autowashpro.entity.CustomerPromotion;
import com.autowashpro.entity.Promotion;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link CustomerPromotion} entities.
 */
@Repository
public interface CustomerPromotionRepository extends JpaRepository<CustomerPromotion, Long> {

    List<CustomerPromotion> findByCustomer(Customer customer);

    List<CustomerPromotion> findByCustomerAndIsUsed(Customer customer, Boolean isUsed);

    Optional<CustomerPromotion> findByCustomerAndPromotion(Customer customer, Promotion promotion);
}
