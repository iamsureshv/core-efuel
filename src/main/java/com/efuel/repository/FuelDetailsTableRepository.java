package com.efuel.repository;

import com.efuel.model.FuelDetailsTable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;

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

//    FuelDetailsTable findByFuelTypeAndPetrolPumpId(String fuelType, Integer petrolPumpId);

    @Query("Select f from FuelDetailsTable f where f.fuelType = :fuelType AND f.petrolPumpId = :petrolPumpId")
    FuelDetailsTable findByFuelTypeAndPetrolPumpId( @Param("fuelType") String fuelType, @Param("petrolPumpId") Integer petrolPumpId);

    @Query("Select f.fuelType from FuelDetailsTable f WHERE f.petrolPumpId = :petrolPumpId")
    List<String> findFuelTypeByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("Select f from FuelDetailsTable f where f.fuelType = :fuelType AND f.petrolPumpId = :petrolPumpId")
    List<FuelDetailsTable> findAllByFuelTypeAndPetrolPumpId(@Param("fuelType") String fuelType,@Param("petrolPumpId") Integer petrolPumpId);

    Collection<FuelDetailsTable> findByPetrolPumpId(Integer petrolPumpId);
}
