package com.efuel.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.efuel.model.SaleCalculation;

public interface SalesCalculationRepository extends JpaRepository<SaleCalculation, Integer> {
	@Query(value = "SELECT * FROM sales_calculations " + "WHERE created_time >= CURRENT_DATE - INTERVAL '5 MONTH' "
			+ "AND petrolpump_id = :petrolPumpId", nativeQuery = true)
	List<SaleCalculation> findLastSixMonthsDataByPetrolPump(@Param("petrolPumpId") Integer petrolPumpId);
    List<SalesCalculation> findAllBySaleId(Integer saleId);
}
