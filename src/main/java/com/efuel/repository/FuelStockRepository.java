package com.efuel.repository;

import com.efuel.model.FuelStock;
import com.efuel.response.FuelStockResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FuelStockRepository extends JpaRepository<FuelStock, Integer> {

    @Query("Select new com.efuel.response.FuelStockResponse(f.id, f.fuelType, f.tankCapacity/1000, fl.currentStock/1000, fl.openingStock/1000, fl.closingStock/1000, f.petrolPumpId, f.tankNumber, 'kl') " +
            "From FuelStock f " +
            "left join FuelStockLog fl on fl.fuelStockId = f.id " +
            "where f.petrolPumpId = :petrolPumpId and Lower(f.status) = 'active'")
    List<FuelStockResponse> getAllFuelStock(@Param("petrolPumpId") Integer petrolPumpId);

    FuelStock findByFuelType(String  fuelType);

    List<FuelStock> findAllFuelStockByPetrolPumpIdAndFuelType(Integer petrolPumpId, String fuelType);
}
