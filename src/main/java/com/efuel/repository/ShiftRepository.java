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
    @Query("SELECT s FROM Shift s WHERE s.month = :month")
    List<Shift> findShiftsByMonth(@Param("month") String month);

    @Query("SELECT s FROM Shift s WHERE s.status = :status")
    List<Shift> findShiftsByStatus(@Param("status") String status);

    @Query("SELECT s FROM Shift s WHERE s.month = :month AND s.status = :status")
    List<Shift> findShiftsByMonthAndStatus(@Param("month") String month, @Param("status") String status);

    Shift findTopByStatusOrderByShiftStartTimeDesc(String status);

    @Query("SELECT s FROM Shift s ORDER BY s.shiftStartTime DESC")
    List<Shift> findTopByOrderByShiftStartTimeDesc();

    @Query("SELECT s FROM Shift s WHERE s.shiftEndTime IS NULL ORDER BY s.shiftStartTime DESC")
    List<Shift> findTopByShiftEndTimeIsNullOrderByShiftStartTimeDesc();
}
