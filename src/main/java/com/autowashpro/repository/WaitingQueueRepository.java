package com.autowashpro.repository;

import com.autowashpro.entity.Booking;
import com.autowashpro.entity.WaitingQueue;
import com.autowashpro.entity.enums.QueueType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Spring Data JPA repository for {@link WaitingQueue} entities.
 */
@Repository
public interface WaitingQueueRepository extends JpaRepository<WaitingQueue, Long> {

    Optional<WaitingQueue> findByBooking(Booking booking);

    List<WaitingQueue> findByQueueTypeOrderByQueuePositionAsc(QueueType queueType);

    @Query("SELECT COALESCE(MAX(wq.queuePosition), 0) FROM WaitingQueue wq WHERE wq.queueType = :queueType")
    int findMaxPositionByQueueType(@Param("queueType") QueueType queueType);
}
