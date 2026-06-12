package com.autowashpro.repository;

import com.autowashpro.entity.Booking;
import com.autowashpro.entity.Customer;
import com.autowashpro.entity.Feedback;
import com.autowashpro.entity.enums.SentimentLabel;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link Feedback} entities.
 */
@Repository
public interface FeedbackRepository extends JpaRepository<Feedback, Long> {

    Optional<Feedback> findByBooking(Booking booking);

    List<Feedback> findByCustomer(Customer customer);

    List<Feedback> findBySentimentLabel(SentimentLabel sentimentLabel);

    @Query("SELECT AVG(f.ratingStars) FROM Feedback f")
    Double findAverageRating();
}
