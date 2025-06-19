package com.efuel.repository;

import com.efuel.model.SaleCalculation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface SaleCalculationRepository extends JpaRepository<SaleCalculation , Integer> {

    @Query(value = "SELECT * FROM sales_calculations " +
            "WHERE to_date(stored_date, 'DD-MM-YYYY') >= CURRENT_DATE - INTERVAL '12 MONTH' " +
            "AND petrolpump_id = :petrolPumpId", nativeQuery = true)
    List<SaleCalculation> findLastSixMonthsDataByPetrolPump(@Param("petrolPumpId") Integer petrolPumpId);



    @Query("SELECT s FROM SaleCalculation s WHERE s.petrolPumpId = :petrolPumpId AND TRIM(s.storedDate) = :storedDate")
    Optional<SaleCalculation> findCalculation(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("storedDate") String storedDate);


    @Query("SELECT sc FROM SaleCalculation sc " +
            "WHERE sc.petrolPumpId = :petrolPumpId " +
            "AND sc.id = :salesCalculationId " +
            "AND TO_CHAR(CAST(sc.storedDate AS DATE), 'DD-MM-YYYY') = :date")
    Optional<SaleCalculation> findByPetrolPumpIdAndStoredDateAndId(@Param("petrolPumpId") Integer petrolPumpId,
                                                                   @Param("date") String date,
                                                                   @Param("salesCalculationId") Integer salesCalculationId);

    @Modifying
    @Query("DELETE FROM SaleCalculation sc " +
            "WHERE sc.petrolPumpId = :petrolPumpId " +
            "AND sc.id = :salesCalculationId " +
            "AND TO_CHAR(CAST(sc.storedDate AS DATE), 'DD-MM-YYYY') = :date")
    void deleteByPetrolPumpIdAndSalesCalculationIdAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                                          @Param("salesCalculationId") Integer salesCalculationId,
                                                          @Param("date") String date);

    List<SaleCalculation> findByPetrolPumpId(Integer petrolPumpId);

    @Query("SELECT s FROM SaleCalculation s WHERE s.petrolPumpId = :petrolPumpId AND s.storedDate LIKE CONCAT(:datePrefix, '%') AND LOWER(s.status) = 'approved' ORDER BY s.createdTime DESC LIMIT 1")
    Optional<SaleCalculation> findLatestByPetrolPumpIdAndStoredDatePrefix(@Param("petrolPumpId") Integer petrolPumpId, @Param("datePrefix") String datePrefix);

    @Query("SELECT s FROM SaleCalculation s WHERE s.petrolPumpId = :petrolPumpId AND LOWER(s.status) = 'approved' ORDER BY s.id DESC LIMIT 1")
    SaleCalculation findLatestSaleCalculationByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);



//    @Query(value = "SELECT * FROM sales_calculation " +
//            "WHERE petrolpump_id = :petrolPumpId " +
//            "AND stored_date LIKE CONCAT(:datePrefix, '%') " +
//            "ORDER BY created_time DESC " +
//            "LIMIT 1",
//            nativeQuery = true)
//    Optional<SaleCalculation> findLatestByPetrolPumpIdAndStoredDatePrefix(
//            @Param("petrolPumpId") Integer petrolPumpId,
//            @Param("datePrefix") String datePrefix);

}
