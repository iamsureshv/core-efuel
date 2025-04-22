package com.efuel.repository;

import com.efuel.model.FuelStockLog;
import com.efuel.response.FuelStockLogResponse;
import com.efuel.response.FuelStockResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.security.core.parameters.P;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FuelStockLogRepository extends JpaRepository<FuelStockLog, Integer> {

    @Query("select new com.efuel.response.FuelStockLogResponse(f.id, f.currentStock/1000, f.openingStock/1000, f.closingStock/1000, f.fuelStockId, f.fuelStock.tankNumber) " +
            "from FuelStockLog f " +
            "where f.fuelStock.petrolPumpId = :petrolPumpId and f.createdTime LIKE CONCAT(:yesterDayDate, '%') and f.fuelStock.fuelType = :fuelType")
    List<FuelStockLogResponse> getAllFuelStockLog(@Param("petrolPumpId") Integer petrolPumpId,
                                                  @Param("yesterDayDate") String yesterDayDate,
                                                  @Param("fuelType") String fuelType);

    List<FuelStockLog> findByFuelStockId(Integer fuelStockId);
}

