package com.efuel.repository;

import com.efuel.model.SalesCalculation;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SalesCalculationRepository extends JpaRepository<SalesCalculation,Integer> {
    List<SalesCalculation> findAllBySaleId(Integer saleId);
}
