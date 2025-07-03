package com.efuel.repository;

import java.util.List;

import com.efuel.model.SalesCalculation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.efuel.model.SaleCalculation;

public interface SalesCalculationRepository extends JpaRepository<SalesCalculation, Integer> {

    List<SalesCalculation> findAllBySaleId(Integer saleId);

    List<SalesCalculation> findByPetrolPumpId(Integer petrolPumpId);
}
