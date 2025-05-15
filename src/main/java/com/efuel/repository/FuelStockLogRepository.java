package com.efuel.repository;

import com.efuel.model.FuelStockLog;
import com.efuel.response.FuelStockLogResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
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

    @Query("SELECT DISTINCT f FROM FuelStockLog f WHERE f.saleId = :saleId")
    List<FuelStockLog> findByFuelSaleId(@Param("saleId") Integer saleId);

    @Query("SELECT f.tankNumber FROM FuelStockLog f WHERE f.fuelStockId = :fuelStockId")
    List<Integer> findTankNumbersByFuelStockId(@Param("fuelStockId") Integer fuelStockId);

    @Query("SELECT fs.fuelType, SUM(fsl.closingStock) FROM FuelStockLog fsl " +
            "JOIN FuelStock fs ON fs.id = fsl.fuelStockId " +
            "WHERE fs.petrolPumpId = :petrolPumpId AND fsl.createdTime = :date " +
            "GROUP BY fs.fuelType")
    List<Object[]> getClosingVolumeByFuelType(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("date") String date);

    @Query("SELECT fs.fuelType, f.closingStock FROM FuelStockLog f " +
            "JOIN FuelStock fs ON fs.id = f.fuelStockId " +
            "WHERE fs.petrolPumpId = :petrolPumpId " +
            "AND f.createdTime LIKE CONCAT(:date, '%')")
    List<Object[]> getClosingVolumeByFuelTypeAndDate(@Param("petrolPumpId") Integer petrolPumpId, @Param("date") String date);

    @Query("SELECT f.openingStock FROM FuelStockLog f WHERE f.fuelStock.petrolPumpId = :petrolPumpId AND f.createdTime = :date")
    Double findOpeningBalanceByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId, @Param("date") String date);

}

