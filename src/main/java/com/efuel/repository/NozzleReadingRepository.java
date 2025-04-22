package com.efuel.repository;

import com.efuel.model.NozzleReading;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface NozzleReadingRepository extends JpaRepository<NozzleReading, Integer> {
    List<NozzleReading> findByFuelSaleId(Integer id);

    @Query(value = """
    SELECT nr.*
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    JOIN dispensing_unit du ON n.dispensing_unit_id = du.id
    WHERE du.petrol_pump_id = :petrolPumpId
    AND nr.date LIKE CONCAT(:date, '%')
""", nativeQuery = true)
    List<NozzleReading> findNozzleReadingByDate(
            @Param("date") String date,
            @Param("petrolPumpId") Integer petrolPumpId
    );

}
