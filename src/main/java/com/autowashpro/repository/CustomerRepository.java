package com.autowashpro.repository;

import com.autowashpro.entity.Customer;
import com.autowashpro.entity.LoyaltyTier;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Customer} entities.
 */
@Repository
public interface CustomerRepository extends JpaRepository<Customer, Long> {

    Optional<Customer> findByPhoneNumber(String phoneNumber);

    List<Customer> findByLoyaltyTier(LoyaltyTier loyaltyTier);

    List<Customer> findByLastCompletedBookingAtBefore(LocalDateTime dateTime);
}
