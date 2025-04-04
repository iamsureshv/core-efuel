package com.efuel.repository;

import com.efuel.model.AdvanceSalary;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.Collection;
import java.util.Date;
import java.util.Optional;

public interface AdvanceSalaryRepository extends JpaRepository<AdvanceSalary,Integer> {
    boolean existsByUserIdAndDate(Integer userId, Date requestedDate);

    @Query("SELECT a FROM AdvanceSalary a ORDER BY a.date DESC")
    Collection<Object> findAllOrderByDateDesc();

    Optional<AdvanceSalary> findByUserIdAndStatus(Integer userId, String pending);
}
