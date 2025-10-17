package com.efuel.repository;

import com.efuel.model.FuelStock;
import com.efuel.model.FuelStockLog;
import com.efuel.model.PetrolPump;
import com.efuel.response.FuelStockResponse;
import com.efuel.response.TankAndStockResponse;
import com.google.api.gax.rpc.ServerStream;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

@Repository
public interface FuelStockRepository extends JpaRepository<FuelStock, Integer> {

    // @Query("Select new com.efuel.response.FuelStockResponse(f.id, f.fuelType, f.tankCapacity/1000, fl.currentStock/1000, fl.openingStock/1000, fl.closingStock/1000, f.petrolPumpId, f.tankNumber, 'KL') " +
    //         "From FuelStock f " +
    //         "left join FuelStockLog fl on fl.fuelStockId = f.id " +
    //         "where f.petrolPumpId = :petrolPumpId and Lower(f.status) = 'active'")
    // List<FuelStockResponse> getAllFuelStock(@Param("petrolPumpId") Integer petrolPumpId);

//    @Query("SELECT new com.efuel.response.FuelStockResponse(" +
//           "f.id, f.fuelType, f.tankCapacity/1000, fl.currentStock/1000, fl.openingStock/1000, fl.closingStock/1000, " +
//           "f.petrolPumpId, f.tankNumber, 'KL') " +
//       "FROM FuelStock f " +
//       "LEFT JOIN FuelStockLog fl ON fl.id = (" +
//           "SELECT MAX(fl2.id) FROM FuelStockLog fl2 WHERE fl2.fuelStockId = f.id" +
//       ") " +
//       "WHERE f.petrolPumpId = :petrolPumpId AND LOWER(f.status) = 'active' " +
//            "ORDER BY  f.tankNumber ASC")
//    List<FuelStockResponse> getAllFuelStock(@Param("petrolPumpId") Integer petrolPumpId);


    @Query(value = """
    SELECT 
        f.id AS id,
        f.fuel_type AS fuelType,
        f.tank_capacity / 1000 AS tankCapacity,
        fl.current_stock / 1000 AS currentStock,
        fl.opening_stock / 1000 AS openingStock,
        fl.closing_stock / 1000 AS closingStock,
        f.petrol_pump_id AS petrolPumpId,
        COALESCE(fl.tank_number, 0) AS tankNumber,
        'KL' AS unit
    FROM fuel_stock f
    LEFT JOIN LATERAL (
        SELECT fl2.current_stock, fl2.opening_stock, fl2.closing_stock, fl2.tank_number
        FROM fuel_stock_log fl2
        WHERE fl2.fuel_stock_id = f.id
        ORDER BY TO_TIMESTAMP(fl2.date, 'DD-MM-YYYY HH24:MI:SS') DESC
        LIMIT 1
    ) fl ON TRUE
    WHERE f.petrol_pump_id = :petrolPumpId
      AND LOWER(f.status) = 'active'
    ORDER BY tankNumber ASC
    """, nativeQuery = true)
    List<Object[]> getAllFuelStock(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("""
    SELECT DISTINCT new com.efuel.response.TankAndStockResponse(
        fs.tankNumber,
        fsl.currentStock,
        fs.id
    )
    FROM FuelStockLog fsl
    JOIN fsl.fuelStock fs on fs.id = fsl.fuelStockId
    WHERE fs.petrolPumpId = :petrolPumpId
      AND fs.fuelType = :fuelType
      AND fsl.createdTime LIKE CONCAT(:yesterdayDate, '%')
""")
    List<TankAndStockResponse> getTankAndStockByPumpAndFuelAndDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("fuelType") String fuelType,
            @Param("yesterdayDate") String yesterdayDate
    );

    @Query("SELECT f.tankNumber FROM FuelStock f WHERE f.fuelType = :fuelType AND f.petrolPumpId = :petrolPumpId")
    Integer findTankNumberByFuelType(@Param("fuelType") String fuelType, @Param("petrolPumpId") Integer petrolPumpId);


    @Query("SELECT f FROM FuelStock f WHERE f.petrolPumpId = :petrolPumpId AND f.fuelType = :fuelType AND f.status = 'ACTIVE'")
    List<FuelStock> findByPetrolPumpIdAndFuelType(Integer petrolPumpId, String fuelType);

    @Query("SELECT f FROM FuelStock f WHERE f.fuelType = :fuelType AND f.tankNumber = :tankNumber AND f.petrolPumpId = :petrolPumpId AND LOWER(f.status) = 'active'")
    Optional<FuelStock> findByFuelTypeAndTankNumberAndPetrolPumpId(@Param("fuelType") String fuelType,
                                                                   @Param("tankNumber") Integer tankNumber,
                                                                   @Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
    SELECT f FROM FuelStock f 
    WHERE f.petrolPumpId = :petrolPumpId
    AND LOWER(f.status) = 'active'
    AND f.tankNumber = :tankNumber
    """)
    Optional<FuelStock> findByTankNumberAndPetrolPumpId(
            @Param("tankNumber") Integer tankNumber,
            @Param("petrolPumpId") Integer petrolPumpId);

    List<FuelStock> findByFuelTypeAndPetrolPumpId(String fuelType, Integer petrolPumpId);

    @Query("SELECT f FROM FuelStock f WHERE f.currentStock < 5 AND f.status = 'ACTIVE'")
    List<FuelStock> findAllLowFuel();

    @Query("SELECT f.tankNumber FROM FuelStock f WHERE f.id = :fuelStockId")
    List<Integer> findTankNumberById(@Param("fuelStockId") Integer fuelStockId);


    @Query(value = """
    SELECT 
        fs.fuel_type AS fuelType,
        COALESCE(SUM((
            SELECT fsl.current_stock
                FROM fuel_stock_log fsl
                WHERE fsl.fuel_stock_id = fs.id
                  AND TO_DATE(fsl.created_time, 'DD-MM-YYYY') BETWEEN TO_DATE(:startDate, 'DD/MM/YYYY') AND TO_DATE(:endDate, 'DD/MM/YYYY')
                  AND fsl.current_stock IS NOT NULL
                ORDER BY TO_DATE(fsl.created_time, 'DD-MM-YYYY') ASC
                LIMIT 1
        )), 0) AS openingStock,
        COALESCE(SUM((
            SELECT SUM(fsl.receipt)
            FROM fuel_stock_log fsl
            WHERE fsl.fuel_stock_id = fs.id
              AND TO_DATE(fsl.created_time, 'DD-MM-YYYY') BETWEEN TO_DATE(:startDate, 'DD/MM/YYYY') AND TO_DATE(:endDate, 'DD/MM/YYYY')
        )), 0) AS receipt,
        COALESCE(SUM((
            SELECT SUM(nr.sale_volume)
            FROM nozzle_reading nr
            LEFT Join nozzle n on nr.nozzle_id = n.id
            LEFT JOIN dispensing_unit d on d.id = n.dispensing_unit_id
            WHERE nr.date IS NOT NULL
              AND d.petrol_pump_id = fs.petrol_pump_id
              AND TO_DATE(nr.date, 'DD/MM/YYYY') BETWEEN TO_DATE(:startDate, 'DD/MM/YYYY') AND TO_DATE(:endDate, 'DD/MM/YYYY')
              AND n.fuel_type = fs.fuel_type  
        )), 0) AS saleStock
    FROM fuel_stock fs
    WHERE fs.petrol_pump_id = :petrolPumpId
    GROUP BY fs.fuel_type
""", nativeQuery = true)
    List<Object[]> findStockReportByPetrolPumpIdAndDateRange(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("startDate") String startDate,
            @Param("endDate") String endDate);

    @Query("SELECT fs FROM FuelStock fs WHERE fs.petrolPumpId = :petrolPumpId AND fs.fuelType IN :fuelTypes")
    List<FuelStock> findByPetrolPumpIdAndFuelTypeIn(@Param("petrolPumpId") Integer petrolPumpId, @Param("fuelTypes") List<String> fuelTypes);

    List<FuelStock> findByPetrolPumpId(Integer petrolPumpId);

    @Query("SELECT f FROM FuelStock f WHERE f.petrolPumpId = :petrolPumpId AND UPPER(f.fuelType) IN :fuelTypes AND f.status = 'ACTIVE'")
    List<FuelStock> findActiveStocks(@Param("petrolPumpId") Integer petrolPumpId, @Param("fuelTypes") List<String> fuelTypes);

    @Query("SELECT DISTINCT f.fuelType FROM FuelStock f WHERE f.petrolPumpId = :petrolPumpId")
    List<String> findAllFuelTypesByPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT fs.id FROM FuelStock fs WHERE fs.petrolPumpId = :pumpId AND fs.fuelType = :fuelType AND fs.tankNumber = :tankNumber")
    List<Integer> findFuelStockIds(@Param("pumpId") Integer pumpId,
                                   @Param("fuelType") String fuelType,
                                   @Param("tankNumber") Integer tankNumber);
//    Collection<Object> findByPetrolPumpIdAndFuelTypes(Integer petrolPumpId, List<String> fuelTypes);
}
