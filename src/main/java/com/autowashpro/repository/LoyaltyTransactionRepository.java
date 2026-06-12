package com.autowashpro.repository;

import com.autowashpro.entity.Booking;
import com.autowashpro.entity.Customer;
import com.autowashpro.entity.LoyaltyTransaction;
import com.autowashpro.entity.enums.LoyaltyTransactionType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Spring Data JPA repository for {@link LoyaltyTransaction} entities.
 */
@Repository
public interface LoyaltyTransactionRepository extends JpaRepository<LoyaltyTransaction, Long> {

    List<LoyaltyTransaction> findByCustomer(Customer customer);

    List<LoyaltyTransaction> findByBooking(Booking booking);

    List<LoyaltyTransaction> findByTransactionType(LoyaltyTransactionType transactionType);

    List<LoyaltyTransaction> findByCustomerAndCreatedAtBefore(Customer customer, LocalDateTime dateTime);

    @Query("SELECT lt FROM LoyaltyTransaction lt WHERE lt.transactionType = 'EARN' AND lt.createdAt < :expiryDate")
    List<LoyaltyTransaction> findExpirableTransactions(@Param("expiryDate") LocalDateTime expiryDate);
}
