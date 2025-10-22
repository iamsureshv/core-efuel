package com.efuel.repository;

import com.efuel.model.Leaves;
import com.efuel.model.User;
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
            "AND l.startTime >= :startDate " +
            "AND (l.endTime = :endDate OR l.endTime < :endDate) " +
            "AND l.status = :status")
    List<Leaves> findLeavesByFilters(@Param("userId") Integer userId,
                                     @Param("startDate") LocalDateTime startDate,
                                     @Param("endDate") LocalDateTime endDate,
                                     @Param("status") String status);


    @Query("""
            SELECT l FROM Leaves l
            JOIN AttendanceDetails a ON a.leave.id = l.id
            WHERE a.id = :attendanceId
            """)
    List<Leaves> findByAttendanceId(Integer attendanceId);


    @Query("""
            SELECT l FROM Leaves l
            WHERE l.status = :status
            AND l.petrolPumpId = :petrolPumpId
            AND l.active = true
            ORDER BY l.startTime DESC
            """)
    List<Leaves> findByStatusAndPetrolPumpId(String status, Integer petrolPumpId);

    List<Leaves> findByUserIdAndStartTimeBetween(Integer userId, LocalDateTime localDateTime, LocalDateTime localDateTime1);

    @Query("""
    SELECT l
    FROM Leaves l
    WHERE l.user.id = :userId
      AND FUNCTION('DATE', l.startTime) <= FUNCTION('DATE', :end)
      AND FUNCTION('DATE', l.endTime) >= FUNCTION('DATE', :start)
      AND l.active = true
      AND l.status in ('Pending', 'Leave')
    """)
    List<Leaves> findOverlappingLeaves(
            @Param("userId") Integer userId,
            @Param("start") LocalDateTime start,
            @Param("end") LocalDateTime end
    );


    @Query("SELECT CASE WHEN COUNT(l) > 0 THEN TRUE ELSE FALSE END " +
            "FROM Leaves l " +
            "WHERE l.user = :user " +
            "AND l.active = true " +
            "AND l.status= 'Leave'"+
            "AND :shiftStart BETWEEN l.startTime AND l.endTime")
    boolean existsActiveLeaveDuringShift(@Param("user") User user,
                                         @Param("shiftStart") LocalDateTime shiftStart);

    @Query("""
    SELECT l
    FROM Leaves l
    WHERE l.user.id = :userId
      AND (FUNCTION('DATE', l.startTime) = FUNCTION('DATE', :start)
           OR FUNCTION('DATE', l.endTime) = FUNCTION('DATE', :end))
      AND l.active = true
      AND l.leaveType = :leaveType
      AND l.status in ('Pending','Leave')
    """)
    List<Leaves> findHalfDayOverlappingLeaves(Integer userId, LocalDateTime start, LocalDateTime end, String leaveType);
}
