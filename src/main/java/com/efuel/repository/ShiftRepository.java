package com.efuel.repository;

import com.efuel.model.Shift;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ShiftRepository extends JpaRepository<Shift, Integer> {

    @Query("SELECT s FROM Shift s WHERE s.shiftEndTime IS NULL ORDER BY s.shiftStartTime DESC")
    List<Shift> findTopByShiftEndTimeIsNullOrderByShiftStartTimeDesc();

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId")
    List<Shift> findByUserId(@Param("userId") Integer userId);

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId AND FUNCTION('TO_CHAR', s.shiftStartTime, 'YYYY-MM') = :month")
    List<Shift> findByMonth(@Param("userId") Integer userId, @Param("month") String month);

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId AND s.status = :status")
    List<Shift> findByStatus(@Param("userId") Integer userId, @Param("status") String status);

    @Query("SELECT s FROM Shift s WHERE s.user.id = :userId AND s.status = :status AND FUNCTION('TO_CHAR', s.shiftStartTime, 'YYYY-MM') = :month")
    List<Shift> findByStatusAndMonth(@Param("userId") Integer userId, @Param("status") String status, @Param("month") String month);

}
