package com.efuel.repository;

import com.efuel.model.Nozzle;
import com.google.api.gax.rpc.ServerStream;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface NozzleRepository extends JpaRepository<Nozzle, Integer> {

    @Query("SELECT n FROM Nozzle n WHERE n.dispensingUnit.unitSerialNo = :dispensingUnitNo")
    List<Nozzle> findByDispensingUnitNo(@Param("dispensingUnitNo") String dispensingUnitNo);


    @Query("SELECT n, d.unitSerialNo FROM Nozzle n JOIN n.dispensingUnit d " +
            "WHERE n.fuelType = :fuelType AND d.petrolPumpId = :petrolPumpId")
    List<Object[]> findNozzlesWithUnitSerialNoByFuelTypeAndPetrolPumpId(
            @Param("fuelType") String fuelType,
            @Param("petrolPumpId") Integer petrolPumpId);


    @Query(value = """
    SELECT nr.id, nr.nozzle_id, nr.opening_reading, nr.closing_reading, nr.date,
           nr.sale_amount, nr.sale_volume, nr.fuel_sale_id, nr.created_time, nr.updated_time,
           n.nozzle_number, n.fuel_type, d.unit_sno
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    JOIN dispensing_unit d ON n.dispensing_unit_id = d.id
    WHERE n.fuel_type = :fuelType
    AND d.petrol_pump_id = :petrolPumpId
    AND nr.date LIKE CONCAT(:date, '%')
""", nativeQuery = true)
    List<Object[]> findNozzleReadingsByPumpIdFuelTypeAndDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("fuelType") String fuelType,
            @Param("date") String date
    );

    Nozzle findByNozzleNumber(Integer nozzleNumber);

    List<Nozzle> findByDispensingUnitId(Integer id);


    @Query("SELECT n FROM Nozzle n WHERE n.dispensingUnit.petrolPumpId = :petrolPumpId")
    List<Nozzle> findByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT n FROM Nozzle n JOIN FETCH n.dispensingUnit")
    List<Nozzle> findAllWithUnit();

    @Query("SELECT n FROM Nozzle n LEFT JOIN n.dispensingUnit du WHERE du.petrolPumpId = :petrolPumpId")
    List<Nozzle> findAllByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);
}
