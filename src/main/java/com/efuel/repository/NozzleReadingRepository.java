package com.efuel.repository;

import com.efuel.model.NozzleReading;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface NozzleReadingRepository extends JpaRepository<NozzleReading, Integer> {
	List<NozzleReading> findByFuelSaleId(Integer id);

//	@Query(value = """
//			SELECT nr.nozzle_id, nr.closing_reading
//			FROM nozzle_reading nr
//			INNER JOIN (
//			    SELECT nozzle_id, MAX(STR_TO_DATE(date, '%d-%m-%Y')) AS max_date
//			    FROM nozzle_reading
//			    WHERE STR_TO_DATE(date, '%d-%m-%Y') <= STR_TO_DATE(:targetDate, '%d-%m-%Y')
//			      AND nozzle_id IN (:nozzleIds)
//			    GROUP BY nozzle_id
//			) sub ON nr.nozzle_id = sub.nozzle_id AND STR_TO_DATE(nr.date, '%d-%m-%Y') = sub.max_date
//			""", nativeQuery = true)
//	List<Object[]> findNozzleIdAndReading(@Param("nozzleIds") List<Integer> nozzleIds,
//			@Param("targetDate") String targetDate);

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

}
