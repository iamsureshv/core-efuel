package com.efuel.repository;

import com.efuel.model.AdvanceSalary;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Date;

public interface AdvanceSalaryRepository extends JpaRepository<AdvanceSalary,Integer> {
    boolean existsByUserIdAndDate(Integer userId, Date requestedDate);
}
