package com.efuel.repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.efuel.model.DensityDetails;

public interface DensityDetailsRepository extends JpaRepository<DensityDetails, Integer> {

	Optional<DensityDetails> findByFuelTypeAndStoreDateAndPetrolPumpId(String fuelType, String date, Integer petrolPumpId);

	@Query(value = "SELECT * FROM density_details " + "WHERE created_time >= CURRENT_DATE - INTERVAL '5 MONTH' "
			+ "AND density_details.petrolpump_id = :petrolPumpId", nativeQuery = true)
	List<DensityDetails> findLastFiveMonthsDataByPetrolPump(@Param("petrolPumpId") Integer petrolPumpId);

	List<DensityDetails> findByStoreDateAndPetrolPumpId(String storeDate, Integer petrolPumpId);

	List<DensityDetails> findByPetrolPumpId(Integer petrolPumpId);

	@Query("select d from DensityDetails d where d.storeDate LIKE CONCAT(:date, '%')")
	List<DensityDetails> findByStoreDate(String date);

	@Query("SELECT d FROM DensityDetails d " +
			"LEFT JOIN FETCH d.preDecantationDensityCheck " +
			"LEFT JOIN FETCH d.postDecantationCheck " +
			"WHERE d.petrolPumpId = :petrolPumpId AND d.createdTime BETWEEN :startDate AND :endDate")
	List<DensityDetails> findWithChecksByPetrolPumpIdAndDateRange(
			@Param("petrolPumpId") Integer petrolPumpId,
			@Param("startDate") LocalDateTime startDate,
			@Param("endDate") LocalDateTime endDate);

    @Query("SELECT DISTINCT d.petrolPumpId FROM DensityDetails d WHERE d.storeDate = :todayDate")
    List<Integer> findAllPetrolPumpIdsByStoreDate(String todayDate);


    @Query(value = "SELECT * FROM density_details " +
            "WHERE to_date(store_date, 'DD/MM/YYYY') >= CURRENT_DATE - INTERVAL '6 MONTH' " +
            "AND petrolpump_id = :petrolPumpId", nativeQuery = true)
    List<DensityDetails> findLastSixMonthsDataByPetrolPump(@Param("petrolPumpId") Integer petrolPumpId);
}
