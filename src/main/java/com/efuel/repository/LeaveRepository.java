package com.efuel.repository;

import com.efuel.model.Leaves;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface LeaveRepository extends JpaRepository<Leaves,Integer> {

    List<Leaves> findByUserId(Integer id);

    @Query("SELECT l FROM Leaves l WHERE l.user.id = :userId AND FUNCTION('TO_CHAR', l.startTime, 'YYYY-MM') = :month")
    List<Leaves> findByUserIdAndMonth(@Param("userId") Integer userId, @Param("month") String month);

}
