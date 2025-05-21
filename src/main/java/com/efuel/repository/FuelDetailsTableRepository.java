package com.efuel.repository;

import com.efuel.model.FuelDetailsTable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;

public interface FuelDetailsTableRepository  extends JpaRepository<FuelDetailsTable,Integer> {

    @Query("SELECT f.price FROM FuelDetailsTable f WHERE DATE(f.createdTime) = :date")
    List<FuelDetailsTable> findFuelPricesByDate(@Param("date") LocalDate date);

    @Query("SELECT DISTINCT f.price FROM FuelDetailsTable f " +
            "WHERE f.fuleType = :fuelType AND f.petrolPumpId = :petrolPumpId ")
    String findPriceByFuelType(@Param("fuelType") String fuelType,
                               @Param("petrolPumpId") Integer petrolPumpId);




}
