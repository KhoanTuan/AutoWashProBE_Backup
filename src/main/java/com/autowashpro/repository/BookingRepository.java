package com.autowashpro.repository;

import com.autowashpro.entity.Booking;
import com.autowashpro.entity.Customer;
import com.autowashpro.entity.enums.BookingStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Booking} entities.
 */
@Repository
public interface BookingRepository extends JpaRepository<Booking, Long> {

    Optional<Booking> findByBookingCode(String bookingCode);

    List<Booking> findByCustomer(Customer customer);

    List<Booking> findByBookingDate(LocalDate bookingDate);

    List<Booking> findByBookingStatus(BookingStatus bookingStatus);

    @Query("SELECT b FROM Booking b WHERE b.cashier.staffId = :cashierId AND b.paymentStatus = 'PAID' AND b.bookingDate = :bookingDate")
    List<Booking> findPaidBookingsByCashierAndDate(@Param("cashierId") Long cashierId,
                                                   @Param("bookingDate") LocalDate bookingDate);
}
