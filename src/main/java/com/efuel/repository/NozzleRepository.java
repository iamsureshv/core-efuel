package com.efuel.repository;

import com.efuel.model.Nozzle;
import com.efuel.response.DispensingResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface NozzleRepository extends JpaRepository<Nozzle, Integer> {

    List<Nozzle> findByDispensingUnitId(Integer id);


    @Query("SELECT n, d.unitSerialNo FROM Nozzle n JOIN n.dispensingUnit d " +
            "WHERE n.fuelType = :fuelType AND d.petrolPumpId = :petrolPumpId")
    List<Object[]> findNozzlesWithUnitSerialNoByFuelTypeAndPetrolPumpId(
            @Param("fuelType") String fuelType,
            @Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
    SELECT nr, n.nozzleNumber, n.fuelType, d.unitSerialNo 
    FROM NozzleReading nr
    JOIN Nozzle n ON nr.nozzleId = n.id
    JOIN DispensingUnit d ON n.dispensingUnitId = d.id
    WHERE n.fuelType = :fuelType
    AND d.petrolPumpId = :petrolPumpId
    AND nr.date = :date
""")
    List<Object[]> findNozzleReadingsByPumpIdFuelTypeAndDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("fuelType") String fuelType,
            @Param("date") String date
    );



    Nozzle findByNozzleNumber(Integer nozzleNumber);
}
