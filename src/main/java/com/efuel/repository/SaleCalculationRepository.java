package com.efuel.repository;

import com.efuel.model.SaleCalculation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface SaleCalculationRepository extends JpaRepository<SaleCalculation , Integer> {

    @Query(value = "SELECT * FROM sales_calculations " + "WHERE created_time >= CURRENT_DATE - INTERVAL '5 MONTH' "
            + "AND petrolpump_id = :petrolPumpId", nativeQuery = true)
    List<SaleCalculation> findLastSixMonthsDataByPetrolPump(@Param("petrolPumpId") Integer petrolPumpId);

    Optional<SaleCalculation> findByPetrolPumpIdAndStoredDate(Integer petrolPumpId, String todaysDate);
}
