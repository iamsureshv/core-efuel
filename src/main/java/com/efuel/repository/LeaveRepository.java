package com.efuel.repository;

import com.efuel.model.Leaves;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface LeaveRepository extends JpaRepository<Leaves, Integer> {
    @Query("SELECT l FROM Leaves l WHERE l.user.id = :userId")
    List<Leaves> findByUserId(@Param("userId") Integer userId);

    @Query("SELECT l FROM Leaves l WHERE l.user.id = :userId " +
            "AND l.startTime BETWEEN :startDate AND :endDate " +
            "AND l.status = :status")
    List<Leaves> findLeavesByFilters(@Param("userId") Integer userId,
                                     @Param("startDate") LocalDateTime startDate,
                                     @Param("endDate") LocalDateTime endDate,
                                     @Param("status") String status);

    Optional<Leaves> findByUserIdAndStartTime(Integer userId, LocalDateTime startTime);

    @Query("SELECT l FROM Leaves l WHERE l.user.id = :userId AND FUNCTION('DATE', l.startTime) = :localDate AND l.leaveType = 'FULL_DAY'")
    Optional<Leaves> findFullDayLeaveByUserIdAndDate(@Param("userId") Integer userId, @Param("localDate") LocalDate localDate);

    List<Leaves> findByStatus(String pending);
}
