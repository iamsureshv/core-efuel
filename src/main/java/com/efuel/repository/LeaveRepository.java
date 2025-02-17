package com.efuel.repository;

import com.efuel.model.Leaves;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface LeaveRepository extends JpaRepository<Leaves, Integer> {
    @Query("SELECT l FROM Leaves l WHERE l.user.id = :userId")
    List<Leaves> findByUserId(@Param("userId") Integer userId);

    @Query("SELECT l FROM Leaves l WHERE l.user.id = :userId " +
            "AND (TO_CHAR(l.startTime, 'MM-YYYY') = :month " +
            "     OR TO_CHAR(l.endTime, 'MM-YYYY') = :month " +
            "     OR (l.startTime <= TO_DATE(:month, 'MM-YYYY') AND l.endTime >= TO_DATE(:month, 'MM-YYYY')))")
    List<Leaves> findByUserIdAndMonth(@Param("userId") Integer userId,
                                      @Param("month") String month);
}
