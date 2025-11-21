package com.efuel.repository;

import com.efuel.model.FuelSale;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface FuelSaleRepository extends JpaRepository<FuelSale, Integer> {


    @Query("""
    SELECT f FROM FuelSale f
    WHERE f.date BETWEEN :start AND :end
      AND f.salesCalculationId IN (
        SELECT n.salesCalculationId
        FROM NozzleReading n
        WHERE n.salesCalculationId IS NOT NULL
          AND n.nozzle.dispensingUnit.petrolPumpId = :pumpId
    )
""")    List<FuelSale> findFuelSalesWithNozzleByPumpAndDate(@Param("pumpId") Integer pumpId, @Param("start") String start, @Param("end") String end);

    @Query("SELECT fs FROM FuelSale fs WHERE fs.dispensingUnit = :dispensingUnit AND fs.date LIKE CONCAT(:date, '%')")
    FuelSale findByDispensingUnitAndDate(@Param("dispensingUnit") String dispensingUnit,
                                         @Param("date") String date);


    @Query("SELECT fs FROM FuelSale fs WHERE fs.petrolPumpId = :petrolPumpId AND fs.date LIKE CONCAT(:date, '%')")
    List<FuelSale> findAllByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                                @Param("date") String date);

    Optional<FuelSale> findByDispensingUnitAndSalesCalculationId(String dispensingUnit, Integer saleCalculationId);

}
