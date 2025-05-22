package com.efuel.repository;

import com.efuel.model.NozzleReading;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.Set;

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

	@Query("SELECT nr.saleAmount, nr.nozzleId FROM NozzleReading nr " +
			"JOIN nr.nozzle n " +
			"JOIN n.dispensingUnit du " +
			"WHERE du.petrolPumpId = :petrolPumpId " +
			"AND TO_DATE(nr.date, 'DD-MM-YYYY') = TO_DATE(:date, 'DD-MM-YYYY')")
	List<Object[]> findByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId, @Param("date") String date);

	@Query(value = """
    SELECT DISTINCT nr.date
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    JOIN dispensing_unit d ON n.dispensing_unit_id = d.id
    WHERE n.fuel_type = :fuelType
      AND d.petrol_pump_id = :petrolPumpId
      AND TO_DATE(nr.date, 'DD-MM-YYYY') BETWEEN TO_DATE(:startDate, 'DD-MM-YYYY') AND TO_DATE(:endDate, 'DD-MM-YYYY')
    ORDER BY nr.date DESC
""", nativeQuery = true)
	List<String> findAllLast30Dates(
			@Param("petrolPumpId") Integer petrolPumpId,
			@Param("fuelType") String fuelType,
			@Param("startDate") String startDate,
			@Param("endDate") String endDate);

	Optional<NozzleReading> findBySalesCalculationIdAndNozzleId(Integer salesCalculationId, Integer nozzleId);

	@Query(value = "SELECT SUM(nr.sale_amount), n.id " +
			"FROM nozzle_reading nr " +
			"JOIN nozzle n ON nr.nozzle_id = n.id " +
			"JOIN dispensing_unit du ON n.dispensing_unit_id = du.id " +
			"WHERE du.petrol_pump_id = :petrolPumpId " +
			"AND TO_DATE(nr.date, 'DD-MM-YYYY') = TO_DATE(:date, 'DD-MM-YYYY') " +
			"GROUP BY n.id",
			nativeQuery = true)
	List<Object[]> getFuelSalesAmountAndNozzleId(@Param("petrolPumpId") Integer petrolPumpId,
												 @Param("date") String date);


	@Query(value = "SELECT TO_CHAR(TO_DATE(nr.date, 'DD-MM-YYYY'), 'YYYY-MM') AS saleMonth, " +
			"COALESCE(SUM(nr.sale_amount), 0) " +
			"FROM nozzle_reading nr " +
			"JOIN nozzle n ON nr.nozzle_id = n.id " +
			"JOIN dispensing_unit du ON n.dispensing_unit_id = du.id " +
			"WHERE du.petrol_pump_id = :petrolPumpId AND n.fuel_type = :fuelType " +
			"GROUP BY TO_CHAR(TO_DATE(nr.date, 'DD-MM-YYYY'), 'YYYY-MM') " +
			"ORDER BY saleMonth DESC", nativeQuery = true)
	List<Object[]> getMonthWiseSales(@Param("petrolPumpId") Integer petrolPumpId,
									 @Param("fuelType") String fuelType);



}
