package com.efuel.repository;

import com.efuel.model.FuelStockLog;
import com.efuel.response.FuelStockLogResponse;
import com.efuel.response.FuelTypeAndTankNumberResponse;
import com.efuel.response.StockReportResponse;
import com.google.api.gax.rpc.ServerStream;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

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


    @Query("SELECT fs.fuelType, SUM(fsl.closingStock) FROM FuelStockLog fsl " +
            "JOIN FuelStock fs ON fs.id = fsl.fuelStockId " +
            "WHERE fs.petrolPumpId = :petrolPumpId AND fsl.createdTime = :date " +
            "GROUP BY fs.fuelType")
    List<Object[]> getClosingVolumeByFuelType(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("date") String date);

//    @Query("SELECT fs.fuelType, f.closingStock FROM FuelStockLog f " +
//            "JOIN FuelStock fs ON fs.id = f.fuelStockId " +
//            "WHERE fs.petrolPumpId = :petrolPumpId " +
//            "AND f.createdTime LIKE CONCAT(:date, '%')")
//    List<Object[]> getClosingVolumeByFuelTypeAndDate(@Param("petrolPumpId") Integer petrolPumpId, @Param("date") String date);

    @Query("SELECT fs.fuelType, f.closingStock, f.fuelStockId, f.tankNumber " +
            "FROM FuelStockLog f " +
            "JOIN FuelStock fs ON fs.id = f.fuelStockId " +
            "WHERE fs.petrolPumpId = :petrolPumpId " +
            "AND f.updatedTime = (" +
            "SELECT MAX(f2.updatedTime) FROM FuelStockLog f2 " +
            "WHERE f2.fuelStockId = fs.id AND f2.updatedTime LIKE CONCAT(:date, '%')" +
            ")")
    List<Object[]> getClosingVolumeByFuelTypeAndDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("date") String date);

    @Query("SELECT s.openingBalance FROM SaleCalculation s " +
            "WHERE s.petrolPumpId = :petrolPumpId " +
            "AND s.createdTime BETWEEN :startOfDay AND :endOfDay")
    Double findOpeningBalanceByPetrolPumpIdAndDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("startOfDay") LocalDateTime startOfDay,
            @Param("endOfDay") LocalDateTime endOfDay);

    @Query(value = "SELECT DISTINCT TO_CHAR(TO_DATE(fsl.created_time, 'DD-MM-YYYY HH24:MI'), 'DD-MM-YYYY') AS createdDate " +
            "FROM fuel_stock_log fsl " +
            "JOIN fuel_stock fs ON fs.id = fsl.fuel_stock_id " +
            "WHERE fs.petrol_pump_id = :petrolPumpId " +
            "AND fs.fuel_type = :fuelType " +
            "AND TO_DATE(fsl.created_time, 'DD-MM-YYYY HH24:MI') " +
            "BETWEEN TO_DATE(:startDate, 'DD-MM-YYYY') AND TO_DATE(:endDate, 'DD-MM-YYYY') " +
            "ORDER BY createdDate DESC",
            nativeQuery = true)
    List<String> findLast30DaysCreatedDates(@Param("petrolPumpId") Integer petrolPumpId,
                                            @Param("fuelType") String fuelType,
                                            @Param("startDate") String startDate,
                                            @Param("endDate") String endDate);


    Optional<FuelStockLog> findByFuelStockId(Integer id);

    int countTankNumbersByFuelStockId(Integer fuelStockId);

    @Query("SELECT fsl FROM FuelStockLog fsl JOIN FETCH fsl.fuelStock fs WHERE fs.petrolPumpId = :petrolPumpId ORDER BY fsl.createdTime")
    List<FuelStockLog> findByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT f FROM FuelStockLog f WHERE f.fuelStock.petrolPumpId = :petrolPumpId AND f.createdTime LIKE :datePrefix ORDER BY f.tankNumber ASC")
    List<FuelStockLog> findByPetrolPumpIdAndCreatedTimeLike(@Param("petrolPumpId") Integer petrolPumpId, @Param("datePrefix") String datePrefix);


    Optional<FuelStockLog> findBySaleId(Integer fuelSaleId);

    @Query("SELECT f FROM FuelStockLog f WHERE f.fuelStockId= :fuelStockId AND f.tankNumber= :tankNumber")
    Optional<FuelStockLog> findTopByFuelStockIdAndTankNumberOrderByCreatedTimeDesc(@Param("fuelStockId") Integer fuelStockId, @Param("tankNumber") Integer tankNumber);

    @Query("SELECT f.id, f.tankNumber, f.fuelType FROM FuelStock f  WHERE f.petrolPumpId = :petrolPumpId AND f.status = 'ACTIVE'")
    List<Object[]> findTankNumberAndFuelTypeByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query(value = "SELECT fs.fuel_type, fsl.current_stock " +
            "FROM fuel_stock fs " +
            "JOIN fuel_stock_log fsl ON fs.id = fsl.fuel_stock_id " +
            "WHERE fs.petrol_pump_id = :petrolPumpId " +
            "AND UPPER(fs.fuel_type) IN (:fuelTypes) " +
            "AND fsl.id = (SELECT MAX(fsl2.id) FROM fuel_stock_log fsl2 WHERE fsl2.fuel_stock_id = fs.id)",
            nativeQuery = true)
    List<Object[]> findFuelTypeAndCurrentStock(@Param("petrolPumpId") Integer petrolPumpId,
                                               @Param("fuelTypes") List<String> fuelTypes);

    @Query(value = """
    SELECT fsl.* 
    FROM fuel_stock_log fsl
    INNER JOIN (
        SELECT fsl2.fuel_stock_id, MAX(fsl2.created_time) AS max_created_at
        FROM fuel_stock_log fsl2
        INNER JOIN fuel_stock fs ON fs.id = fsl2.fuel_stock_id
        WHERE fs.petrol_pump_id = :petrolPumpId
        AND fs.fuel_type IN (:fuelTypes)
        GROUP BY fsl2.fuel_stock_id
    ) latest ON fsl.fuel_stock_id = latest.fuel_stock_id AND fsl.created_time = latest.max_created_at
""", nativeQuery = true)
    List<FuelStockLog> findLatestLogs(@Param("petrolPumpId") Integer petrolPumpId,
                                      @Param("fuelTypes") List<String> fuelTypes);


//    @Query(value = """
//    SELECT
//        fs.fuel_type AS fuelType,
//        COALESCE((
//            SELECT fsl.current_stock
//            FROM fuel_stock_log fsl
//            WHERE fsl.fuel_stock_id = fs.id
//              AND TO_DATE(fsl.created_time, 'DD-MM-YYYY') = TO_DATE(:startDate, 'DD/MM/YYYY')
//            ORDER BY TO_DATE(fsl.created_time, 'DD-MM-YYYY') ASC
//            LIMIT 1
//        ), 0) AS openingStock,
//        COALESCE((
//            SELECT SUM(fsl.receipt)
//            FROM fuel_stock_log fsl
//            WHERE fsl.fuel_stock_id = fs.id
//              AND TO_DATE(fsl.created_time, 'DD-MM-YYYY') BETWEEN TO_DATE(:startDate, 'DD/MM/YYYY') AND TO_DATE(:endDate, 'DD/MM/YYYY')
//        ), 0) AS receipt,
//        COALESCE((
//            SELECT SUM(nr.sale_volume)
//            FROM nozzle_reading nr
//            WHERE nr.sales_calculation_id IS NOT NULL
//              AND nr.date IS NOT NULL
//              AND TO_DATE(nr.date, 'DD/MM/YYYY') BETWEEN TO_DATE(:startDate, 'DD/MM/YYYY') AND TO_DATE(:endDate, 'DD/MM/YYYY')
//        ), 0) AS saleStock
//    FROM fuel_stock fs
//    WHERE fs.petrol_pump_id = :petrolPumpId
//""", nativeQuery = true)
//    List<Object[]> findStockReportByPetrolPumpIdAndDateRange(
//            @Param("petrolPumpId") Integer petrolPumpId,
//            @Param("startDate") String startDate,
//            @Param("endDate") String endDate);



    @Query(value = """
            SELECT fsl
            FROM FuelStockLog fsl
            Left JOIN FETCH fsl.fuelStock fs
            WHERE fs.petrolPumpId = :petrolPumpId
              AND FUNCTION('to_date', fsl.createdTime, 'DD-MM-YYYY') 
                  BETWEEN FUNCTION('to_date', :fromDate, 'DD-MM-YYYY') 
                  AND FUNCTION('to_date', :toDate, 'DD-MM-YYYY')
            ORDER BY fsl.createdTime ASC
            """)
    List<FuelStockLog> findByPetrolPumpIdAndCreatedTimeBetween(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("fromDate") String fromDate,
            @Param("toDate") String toDate
    );




}


