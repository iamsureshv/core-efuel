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
import java.util.Set;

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

    @Query("""
    SELECT fs.fuelType, f.currentStock, f.fuelStockId, f.tankNumber
    FROM FuelStockLog f
    JOIN FuelStock fs ON fs.id = f.fuelStockId
    WHERE fs.petrolPumpId = :petrolPumpId
      AND f.date LIKE CONCAT(:date, '%')
      AND COALESCE(f.updatedTime, f.createdTime) = (
          SELECT MAX(COALESCE(f2.updatedTime, f2.createdTime))
          FROM FuelStockLog f2
          WHERE f2.fuelStockId = fs.id
            AND f2.date LIKE CONCAT(:date, '%')
      )
""")

//    @Query(value = """
//    SELECT fs.fuel_type, f.current_stock, f.fuel_stock_id, f.tank_number
//    FROM fuel_stock_log f
//    JOIN fuel_stock fs ON fs.id = f.fuel_stock_id
//    WHERE fs.petrol_pump_id = :petrolPumpId
//      AND f.date LIKE CONCAT(:date, '%')   -- :date = '31/01/2025'
//      AND STR_TO_DATE(f.date, '%d/%m/%Y %H:%i') = (
//          SELECT MAX(STR_TO_DATE(f2.date, '%d/%m/%Y %H:%i'))
//          FROM fuel_stock_log f2
//          WHERE f2.fuel_stock_id = fs.id
//            AND f2.date LIKE CONCAT(:date, '%')
//      )
//""", nativeQuery = true)
    List<Object[]> getClosingVolumeByFuelTypeAndDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("date") String date);




//    @Query(value = "SELECT DISTINCT TO_CHAR(TO_DATE(fsl.created_time, 'DD-MM-YYYY HH24:MI'), 'DD-MM-YYYY') AS createdDate " +
//            "FROM fuel_stock_log fsl " +
//            "JOIN fuel_stock fs ON fs.id = fsl.fuel_stock_id " +
//            "WHERE fs.petrol_pump_id = :petrolPumpId " +
//            "AND fs.fuel_type = :fuelType " +
//            "AND fs.status = 'ACTIVE' " +
//            "AND TO_DATE(fsl.date, 'DD-MM-YYYY HH24:MI') " +
//            "BETWEEN TO_DATE(:startDate, 'DD-MM-YYYY') AND TO_DATE(:endDate, 'DD-MM-YYYY') " +
//            "ORDER BY createdDate DESC",
//            nativeQuery = true)
@Query(value = """
    SELECT TO_CHAR(d.log_date, 'DD-MM-YYYY') AS formatted_date
    FROM (
        SELECT DISTINCT
            DATE(TO_DATE(fsl.date, 'DD-MM-YYYY HH24:MI')) AS log_date,
            TO_DATE(fsl.date, 'DD-MM-YYYY HH24:MI')       AS sort_ts
        FROM fuel_stock_log fsl
        JOIN fuel_stock fs ON fs.id = fsl.fuel_stock_id
        WHERE fs.petrol_pump_id = :petrolPumpId
          AND fs.fuel_type = :fuelType
          AND fs.status = 'ACTIVE'
          AND TO_DATE(fsl.date, 'DD-MM-YYYY HH24:MI') >= TO_DATE(:startDate, 'DD-MM-YYYY')
          AND TO_DATE(fsl.date, 'DD-MM-YYYY HH24:MI') <  TO_DATE(:endDate, 'DD-MM-YYYY')
    ) d
    ORDER BY d.sort_ts DESC
    """,
        nativeQuery = true)
    List<String> findLast30DaysCreatedDates(@Param("petrolPumpId") Integer petrolPumpId,
                                            @Param("fuelType") String fuelType,
                                            @Param("startDate") String startDate,
                                            @Param("endDate") String endDate);


    @Query(value = "SELECT * FROM fuel_stock_log fsl " +
            "WHERE fsl.fuel_stock_id = :fuelStockId " +
            "ORDER BY fsl.date DESC " +
            "LIMIT 1",
            nativeQuery = true)
    Optional<FuelStockLog> findByFuelStockId(Integer fuelStockId);

    int countTankNumbersByFuelStockId(Integer fuelStockId);

    @Query("SELECT fsl FROM FuelStockLog fsl JOIN FETCH fsl.fuelStock fs WHERE fs.petrolPumpId = :petrolPumpId ORDER BY fsl.createdTime")
    List<FuelStockLog> findByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT f FROM FuelStockLog f WHERE f.fuelStock.petrolPumpId = :petrolPumpId AND f.fuelStock.status = 'ACTIVE' AND f.date LIKE :datePrefix ORDER BY f.tankNumber ASC")
    List<FuelStockLog> findByPetrolPumpIdAndCreatedTimeLike(@Param("petrolPumpId") Integer petrolPumpId, @Param("datePrefix") String datePrefix);


    Optional<FuelStockLog> findBySaleId(Integer fuelSaleId);

    @Query("SELECT f FROM FuelStockLog f WHERE f.fuelStockId= :fuelStockId AND f.tankNumber= :tankNumber AND f.createdTime LIKE CONCAT(:date, '%') ORDER BY f.createdTime DESC")
    Optional<FuelStockLog> findTopByFuelStockIdAndTankNumberOrderByCreatedTimeDesc(@Param("fuelStockId") Integer fuelStockId, @Param("tankNumber") Integer tankNumber, String date);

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


    @Query("SELECT f FROM FuelStockLog f WHERE f.createdTime = :createdTime AND f.fuelStockId = :fuelStockId")
    FuelStockLog findByDateAndPumpId(@Param("createdTime") String createdTime, @Param("fuelStockId") Integer fuelStockId);


    @Query("SELECT f FROM FuelStockLog f " +
            "WHERE f.fuelStock.petrolPumpId = :petrolPumpId " +
            "AND f.tankNumber = :tankNumber " +
            "AND f.fuelStock.status = 'ACTIVE' " +
            "AND f.createdTime LIKE CONCAT(:yesterday, '%') " +
            "ORDER BY f.createdTime DESC")
    FuelStockLog findYesterdayClosingStock(Integer petrolPumpId, Integer tankNumber, String yesterday);


    @Query("SELECT f FROM FuelStockLog f WHERE f.fuelStockId = :fuelStockId AND f.date = :date AND f.tankNumber = :tankNumber")
    FuelStockLog findExistingLog(@Param("fuelStockId") Integer fuelStockId,
                                 @Param("date") String date,

                                 @Param("tankNumber") Integer tankNumber);



    @Query("""
    select fsl from FuelStockLog fsl
    join fsl.fuelStock fs
    where fs.petrolPumpId = :petrolPumpId
      and fsl.createdTime in :dates
      and fs.status = 'ACTIVE'
""")
    List<FuelStockLog> fetchYesterdayClosingStocksBulk(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("dates") Set<String> dates
    );

}


