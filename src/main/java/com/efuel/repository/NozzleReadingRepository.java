package com.efuel.repository;

import com.efuel.model.NozzleReading;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface NozzleReadingRepository extends JpaRepository<NozzleReading, Integer> {

	@Query(value = """
			SELECT nr.nozzle_id, nr.closing_reading
			FROM nozzle_reading nr
			INNER JOIN (
			    SELECT nozzle_id, MAX(TO_DATE(date, 'DD-MM-YYYY')) AS max_date
			    FROM nozzle_reading
			    WHERE TO_DATE(date, 'DD-MM-YYYY') <= TO_DATE(:maxDate, 'DD-MM-YYYY')
			      AND nozzle_id IN (:nozzleIds)
			    GROUP BY nozzle_id
			) sub ON nr.nozzle_id = sub.nozzle_id
			     AND TO_DATE(nr.date, 'DD-MM-YYYY') = sub.max_date
			""", nativeQuery = true)
	List<Object[]> findNearestClosingReadings(@Param("nozzleIds") List<Integer> nozzleIds,
			@Param("maxDate") String maxDate);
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


	@Query(value = """
    SELECT nr.*
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    WHERE n.petrol_pump_id = :petrolPumpId
    AND nr.date LIKE CONCAT(:date, '%')
""", nativeQuery = true)
	List<NozzleReading> findByPetrolPumpIdAndCreatedTime(
			@Param("petrolPumpId") Integer petrolPumpId,
			@Param("date") String date
	);

	@Query("SELECT nr FROM NozzleReading nr " +
			"JOIN nr.nozzle n " +
			"JOIN n.dispensingUnit du " +
			"WHERE du.petrolPumpId = :petrolPumpId AND nr.date = :date")
	List<NozzleReading> findByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId, @Param("date") String date);

}
