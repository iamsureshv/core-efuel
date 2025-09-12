package com.efuel.repository;

import com.efuel.model.Shift;
import com.efuel.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface ShiftRepository extends JpaRepository<Shift, Integer> {

    @Query("SELECT s FROM Shift s WHERE s.shiftEndTime IS NULL ORDER BY s.shiftStartTime DESC")
    List<Shift> findTopByShiftEndTimeIsNullOrderByShiftStartTimeDesc();

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId " +
            "AND s.shiftStartTime >= :startDate " +
            "AND s.shiftEndTime <= :endDate " +
            "ORDER BY s.shiftStartTime DESC")
    List<Shift> findShiftsByUserAndDateRange(@Param("userId") Integer userId,
                                             @Param("startDate") LocalDateTime startDate,
                                             @Param("endDate") LocalDateTime endDate);

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId AND FUNCTION('DATE', s.shiftStartTime) = :date")
    Optional<Shift> findByUserIdAndShiftStartDate(@Param("userId") Integer userId, @Param("date") LocalDate date);

    Optional<Object> findTopByUserIdAndShiftEndTimeIsNullOrderByShiftStartTimeDesc(Integer userId);

    @Query("SELECT COUNT(s) > 0 FROM Shift s WHERE s.user = :user AND s.shiftStartTime BETWEEN :startOfDay AND :endOfDay")
    boolean existsByUserAndShiftStartTimeBetween(@Param("user") User user,
                                                 @Param("startOfDay") LocalDateTime startOfDay,
                                                 @Param("endOfDay") LocalDateTime endOfDay);

    boolean existsByUserAndShiftEndTimeBetween(User user, LocalDateTime shiftStart, LocalDateTime localDateTime);

    Optional<Shift> findTopByUserIdOrderByShiftStartTimeDesc(Integer userId);

    @Query("SELECT s FROM Shift s " +
            "WHERE s.petrolPumpId = :petrolPumpId " +
            "AND s.status = 'Ongoing'")
    List<Shift> findActiveShiftsByPetrolPumpId(Integer petrolPumpId);

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId " +
            "AND s.shiftStartTime >= :startLocalDateTime")
    List<Shift> findShiftsByUserAndStartDate(Integer userId, LocalDateTime startLocalDateTime);

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId "+
            "AND s.shiftDate = :startDate")
    List<Shift> findByStartDateAndUserId(Integer userId, String startDate);
}
