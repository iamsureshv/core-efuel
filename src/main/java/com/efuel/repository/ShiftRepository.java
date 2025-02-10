package com.efuel.repository;

import com.efuel.model.Shift;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ShiftRepository extends JpaRepository<Shift, Integer> {

    Shift findTopByStatusOrderByShiftStartTimeDesc(String present);

    // Remove the findByFileName method since it's not valid
    // Shift findByFileName(String fileName);

    Shift findByStartFileNameOrEndFileName(String startFileName, String endFileName);
}
