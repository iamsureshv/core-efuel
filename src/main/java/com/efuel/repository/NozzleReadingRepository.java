package com.efuel.repository;

import com.efuel.model.NozzleReading;
import com.efuel.response.FuelResponseForProfitLoss;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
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

	@Query("SELECT nr FROM NozzleReading nr WHERE nr.fuelSaleId = :fuelSaleId")
	List<NozzleReading> findByFuelSaleId(@Param("fuelSaleId") Integer fuelSaleId);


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

    @Query("""
            SELECT nr FROM NozzleReading nr
            JOIN nr.nozzle n
            JOIN n.dispensingUnit du
            WHERE du.petrolPumpId = :petrolPumpId
            AND nr.date LIKE CONCAT(:date, '%')
            """)
    List<NozzleReading> fetchByPetrolPumpIdAndDate(Integer petrolPumpId, String date);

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

//	@Query(value = "SELECT SUM(nr.sale_amount), n.id " +
//			"FROM nozzle_reading nr " +
//			"JOIN nozzle n ON nr.nozzle_id = n.id " +
//			"JOIN dispensing_unit du ON n.dispensing_unit_id = du.id " +
//			"WHERE du.petrol_pump_id = :petrolPumpId " +
//			"AND TO_DATE(nr.date, 'DD-MM-YYYY') >= TO_DATE(:sixMonthsAgoStr, 'DD-MM-YYYY') " +
//			"GROUP BY n.id",
//			nativeQuery = true)


    @Query(value =
            "SELECT COALESCE(SUM(nr.sale_amount), 0) AS sale_amount, n.id " +
                    "FROM nozzle_reading nr " +
                    "JOIN nozzle n ON nr.nozzle_id = n.id " +
                    "JOIN dispensing_unit du ON n.dispensing_unit_id = du.id " +
                    "WHERE du.petrol_pump_id = :petrolPumpId " +
                    "AND TO_TIMESTAMP(nr.date, 'DD-MM-YYYY HH24:MI') >= TO_TIMESTAMP(:sixMonthsAgoStr, 'DD-MM-YYYY') " +
                    "GROUP BY n.id",
            nativeQuery = true)
	List<Object[]> getFuelSalesAmountAndNozzleId(@Param("petrolPumpId") Integer petrolPumpId,
												 @Param("sixMonthsAgoStr") String sixMonthsAgoStr);

	@Query(value = "SELECT nr.sale_amount, nr.nozzle_id " +
			"FROM nozzle_reading nr " +
			"JOIN nozzle n ON nr.nozzle_id = n.id " +
			"JOIN dispensing_unit du ON n.dispensing_unit_id = du.id " +
			"WHERE du.petrol_pump_id = :petrolPumpId " +
			"AND TO_DATE(nr.date, 'DD-MM-YYYY') = TO_DATE(:date, 'DD-MM-YYYY')",
			nativeQuery = true)
	List<Object[]> getDailySalesAmountAndNozzleId(@Param("petrolPumpId") Integer petrolPumpId,
												  @Param("date") String date);




	@Query(value = "SELECT TO_CHAR(TO_DATE(nr.date, 'DD-MM-YYYY'), 'YYYY-MM') AS saleMonth, " +
			"       COALESCE(SUM(nr.sale_amount), 0) " +
			"FROM nozzle_reading nr " +
			"JOIN nozzle n ON nr.nozzle_id = n.id " +
			"JOIN dispensing_unit du ON n.dispensing_unit_id = du.id " +
			"WHERE du.petrol_pump_id = :petrolPumpId " +
			"  AND LOWER(n.fuel_type) = LOWER(:fuelType) " +
			"GROUP BY TO_CHAR(TO_DATE(nr.date, 'DD-MM-YYYY'), 'YYYY-MM') " +
			"ORDER BY saleMonth DESC", nativeQuery = true)
	List<Object[]> getMonthWiseSales(@Param("petrolPumpId") Integer petrolPumpId,
									 @Param("fuelType") String fuelType);



//	@Query(value = """
//    SELECT nr.nozzle_id, nr.opening_reading, nr.closing_reading, nr.sale_volume, nr.sale_amount, nr.cumulative_volume,
//           n.nozzle_number
//    FROM nozzle_reading nr
//    INNER JOIN fuel_sale fs ON nr.fuel_sale_id = fs.id
//    INNER JOIN nozzle n ON nr.nozzle_id = n.id
//    WHERE fs.dispensing_unit = :dispensingUnit
//      AND nr.date LIKE CONCAT(:date, '%')
//""", nativeQuery = true)
//	List<Object[]> findSalesData(@Param("dispensingUnit") String dispensingUnit, @Param("date") String date);


	@Query(value = """
    SELECT nr.nozzle_id, nr.opening_reading, nr.closing_reading, nr.sale_volume, nr.sale_amount, nr.cumulative_volume,
           n.nozzle_number, n.fuel_type
    FROM nozzle_reading nr
    INNER JOIN fuel_sale fs ON nr.fuel_sale_id = fs.id 
    INNER JOIN nozzle n ON nr.nozzle_id = n.id
    WHERE fs.dispensing_unit = :dispensingUnit
      AND nr.date LIKE CONCAT(:date, '%')
""", nativeQuery = true)
	List<Object[]> findSalesData(@Param("dispensingUnit") String dispensingUnit, @Param("date") String date);



	@Query(value = "SELECT TO_CHAR(TO_DATE(nr.date, 'DD-MM-YYYY'), 'YYYY-MM') AS saleMonth, " +
			"       LOWER(n.fuel_type) AS fuelType, " +
			"       COALESCE(SUM(nr.sale_amount), 0) AS totalSales " +
			"FROM nozzle_reading nr " +
			"JOIN nozzle n ON nr.nozzle_id = n.id " +
			"JOIN dispensing_unit du ON n.dispensing_unit_id = du.id " +
			"WHERE du.petrol_pump_id = :petrolPumpId " +
			"GROUP BY TO_CHAR(TO_DATE(nr.date, 'DD-MM-YYYY'), 'YYYY-MM'), LOWER(n.fuel_type) " +
			"ORDER BY saleMonth DESC, fuelType",
			nativeQuery = true)
	List<Object[]> getMonthWiseSalesGroupedByFuelType(@Param("petrolPumpId") Integer petrolPumpId);

	@Query("""
    SELECT new com.efuel.response.FuelResponseForProfitLoss(
    	null,
        n.fuelType,
        SUM(nr.saleVolume),
        SUM(nr.saleVolume) * COALESCE(s.number, 0)
    )
    FROM NozzleReading nr
    JOIN nr.nozzle n
    JOIN n.dispensingUnit du
    LEFT JOIN SellerMargin s ON s.petrolPumpId = du.petrolPumpId AND s.fuelType = n.fuelType
    WHERE du.petrolPumpId = :petrolPumpId
      AND FUNCTION('TO_CHAR', FUNCTION('TO_DATE', nr.date, 'DD-MM-YYYY HH24:MI'), 'FMMonth-YYYY') = :monthYear
    GROUP BY n.fuelType, s.number
""")
	List<FuelResponseForProfitLoss> getFuelSalesByPumpAndMonth(
			@Param("petrolPumpId") Integer petrolPumpId,
			@Param("monthYear") String monthYear  // e.g., "May-2025"
	);

	@Query(value = """
    SELECT 
        TO_DATE(nr.date, 'DD-MM-YYYY') AS sale_date,
        nr.nozzle_id,
        SUM(nr.sale_amount) AS total_sale_amount
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    JOIN dispensing_unit du ON n.dispensing_unit_id = du.id
    WHERE du.petrol_pump_id = :petrolPumpId
    GROUP BY TO_DATE(nr.date, 'DD-MM-YYYY'), nr.nozzle_id
    ORDER BY sale_date DESC
    """, nativeQuery = true)
	List<Object[]> getAllDailySalesAmountAndNozzleIdWithDate(@Param("petrolPumpId") Integer petrolPumpId);


	@Query(value = """
    SELECT 
        COALESCE(SUM(nr.sale_amount), 0) AS total_revenue,
        COALESCE(SUM(nr.sale_volume), 0) AS total_volume
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    JOIN dispensing_unit du ON n.dispensing_unit_id = du.id
    WHERE du.petrol_pump_id = :petrolPumpId
      AND TO_TIMESTAMP(nr.date, 'DD-MM-YYYY HH24:MI') BETWEEN :startDate AND :endDate
    """, nativeQuery = true)
	Map<String, Object> getRevenueAndVolumeByDateRange(
			@Param("petrolPumpId") Integer petrolPumpId,
			@Param("startDate") LocalDateTime startDate,
			@Param("endDate") LocalDateTime endDate
	);



	@Query(value = """
    SELECT 
        TO_DATE(nr.date, 'DD-MM-YYYY') AS sale_date,
        nr.nozzle_id,
        SUM(nr.sale_amount) AS total_sale_amount
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    JOIN dispensing_unit du ON n.dispensing_unit_id = du.id
    WHERE du.petrol_pump_id = :petrolPumpId
      AND TO_DATE(nr.date, 'DD-MM-YYYY') IN :dates
    GROUP BY TO_DATE(nr.date, 'DD-MM-YYYY'), nr.nozzle_id
""", nativeQuery = true)
	List<Object[]> findFuelSalesForMultipleDates(
			@Param("petrolPumpId") Integer petrolPumpId,
			@Param("dates") List<LocalDate> dates
	);

	@Query(value = """
    SELECT nr.sale_amount,nr.sale_volume, n.fuel_type
    FROM nozzle_reading nr
    JOIN nozzle n ON nr.nozzle_id = n.id
    JOIN fuel_sale fs ON nr.fuel_sale_id = fs.id
    WHERE fs.petrol_pump_id = :petrolPumpId
      AND nr.date LIKE CONCAT(:date, '%')
""", nativeQuery = true)
	List<Object[]> findFuelSalesWithFuelType(@Param("petrolPumpId") Integer petrolPumpId, @Param("date") String date);

	@Query("SELECT nr FROM NozzleReading nr " +
			"WHERE nr.date = :saleDate " +
			"AND nr.nozzleId IN (SELECT n.id FROM Nozzle n WHERE n.dispensingUnitId = :petrolPumpId)")
	List<NozzleReading> findByDateAndPumpId(@Param("saleDate") String saleDate,
											@Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
            SELECT nr FROM NozzleReading nr
            JOIN nr.nozzle n
            JOIN n.dispensingUnit du
            WHERE du.petrolPumpId = :petrolPumpId
            AND TO_DATE(nr.date, 'DD-MM-YYYY') BETWEEN TO_DATE(:fromDate, 'DD-MM-YYYY') AND TO_DATE(:toDate, 'DD-MM-YYYY')
            ORDER BY TO_DATE(nr.date, 'DD-MM-YYYY') DESC
            """)
    List<NozzleReading> fetchByPetrolPumpIdAndDateRange(Integer petrolPumpId, String fromDate, String toDate);

	@Query("""
    select nr from NozzleReading nr
    join nr.nozzle n
    join n.dispensingUnit du
    where du.petrolPumpId = :petrolPumpId
      and nr.date in :dates
""")
	List<NozzleReading> fetchByPetrolPumpIdAndDates(
			@Param("petrolPumpId") Integer petrolPumpId,
			@Param("dates") Set<String> dates
	);


	@Query("SELECT nr FROM NozzleReading nr WHERE nr.nozzleId IN :nozzleIds " +
			"AND nr.id = (SELECT MAX(nr2.id) FROM NozzleReading nr2 WHERE nr2.nozzleId = nr.nozzleId)")
	List<NozzleReading> findLatestReadingsByNozzleIds(@Param("nozzleIds") List<Integer> nozzleIds);
}
