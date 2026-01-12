package com.efuel.repository;

import com.efuel.model.FuelDetailsTable;
import com.efuel.response.FuelPriceResponse;
import com.google.api.gax.rpc.ServerStream;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public interface FuelDetailsTableRepository  extends JpaRepository<FuelDetailsTable,Integer> {

    @Query("SELECT f.price FROM FuelDetailsTable f WHERE DATE(f.createdTime) = :date")
    List<FuelDetailsTable> findFuelPricesByDate(@Param("date") LocalDate date);



    @Query("""
       SELECT f.price
         FROM FuelDetailsTable f
        WHERE f.fuelType       = :fuelType
          AND f.petrolPumpId   = :petrolPumpId
       """)
    List<String> findLatestPriceByFuelType(
            @Param("fuelType") String fuelType,
            @Param("petrolPumpId") Integer petrolPumpId
    );

    @Query("""
    SELECT f 
    FROM FuelDetailsTable f
    WHERE f.petrolPumpId = :petrolPumpId 
    AND f.createdTime = (
        SELECT MAX(f2.createdTime) 
        FROM FuelDetailsTable f2 
        WHERE f2.petrolPumpId = :petrolPumpId 
        AND f2.fuelType = f.fuelType
    )
""")
    List<FuelDetailsTable> findLatestPriceByFuelType(@Param("petrolPumpId") Integer petrolPumpId);


//    FuelDetailsTable findByFuelTypeAndPetrolPumpId(String fuelType, Integer petrolPumpId);

    @Query("Select f from FuelDetailsTable f where f.fuelType = :fuelType AND f.petrolPumpId = :petrolPumpId")
    FuelDetailsTable findByFuelTypeAndPetrolPumpId( @Param("fuelType") String fuelType, @Param("petrolPumpId") Integer petrolPumpId);

    @Query("Select f.fuelType from FuelDetailsTable f WHERE f.petrolPumpId = :petrolPumpId")
    List<String> findFuelTypeByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("Select f from FuelDetailsTable f where f.fuelType = :fuelType AND f.petrolPumpId = :petrolPumpId")
    List<FuelDetailsTable> findAllByFuelTypeAndPetrolPumpId(@Param("fuelType") String fuelType,@Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
            Select f from FuelDetailsTable f where f.petrolPumpId = :petrolPumpId
            Order by f.fuelType ASC
            """)
    List<FuelDetailsTable> findByPetrolPumpId(Integer petrolPumpId);

    @Query("""
    SELECT f.fuelType, f.price
    FROM FuelDetailsTable f
    WHERE f.petrolPumpId = :petrolPumpId
      AND f.createdTime = (
          SELECT MAX(f2.createdTime)
          FROM FuelDetailsTable f2
          WHERE f2.fuelType = f.fuelType AND f2.petrolPumpId = f.petrolPumpId
      )
""")
    List<Object[]> findLatestFuelPrices(@Param("petrolPumpId") Integer petrolPumpId);

    @Query(value = """
    SELECT fuel_type, MAX(price)
    FROM fuel_details_table
    WHERE petrol_pump_id = :petrolPumpId
    GROUP BY fuel_type
""", nativeQuery = true)
    List<Object[]> findAllLatestPricesGroupedByFuelType(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT new com.efuel.response.FuelPriceResponse(f.id, f.fuelType, f.price) " +
            "FROM FuelDetailsTable f WHERE f.petrolPumpId = :petrolPumpId")
    List<FuelPriceResponse> findFuelTypesAndPricesByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("SELECT DISTINCT f.fuelType FROM FuelDetailsTable f WHERE f.petrolPumpId = :petrolPumpId")
    List<String> findFuelTypesByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT f FROM FuelDetailsTable f " +
            "WHERE f.petrolPumpId = :petrolPumpId " +
            "ORDER BY f.createdTime DESC LIMIT 1")
    FuelDetailsTable findLatestByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);//    List<FuelDetailsTable> findByPetrolPumpId(Integer petrolPumpId);

    @Query("""
       SELECT f.price
         FROM FuelDetailsTable f
        WHERE f.fuelType       = :fuelType
          AND f.petrolPumpId   = :petrolPumpId
        ORDER BY f.createdTime DESC
        LIMIT 1
       """)
    Double findPricePerLitre(String fuelType, Integer petrolPumpId);
}
