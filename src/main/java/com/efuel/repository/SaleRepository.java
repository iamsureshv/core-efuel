package com.efuel.repository;

import com.efuel.model.PurchaseDetails;
import com.efuel.model.Sale;
import com.efuel.model.SalesCalculation;
import com.efuel.response.SaleDateWithUserResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.List;
import java.util.Set;

@Repository
public interface SaleRepository extends JpaRepository<Sale, Integer> {

    @Query(value = """
    SELECT sc.tank_number, sc.testing_quantity, sc.yesterday_sales,
           sc.todays_sales, sc.cumulative_sales
    FROM sales_calculation sc
    LEFT JOIN sale s ON s.id = sc.sale_id
    WHERE s.petrol_pump_id = :petrolPumpId
      AND s.sale_date LIKE CONCAT(:saleDate, '%')
      AND s.fuel_type = :fuelType
""", nativeQuery = true)
    List<Object[]> findByPetrolPumpIdAndCreatedDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("saleDate") String saleDate,
            @Param("fuelType") String fuelType
    );

    @Query("SELECT new com.efuel.response.SaleDateWithUserResponse(s.saleDate, s.user.fullName) FROM Sale s WHERE s.petrolPumpId = :petrolPumpId")
    Set<SaleDateWithUserResponse> getAllFuelSoldDatesWithUserName(@Param("petrolPumpId") Integer petrolPumpId);


    boolean existsByFuelTypeAndSaleDateAndPetrolPumpId(String fuelType, String todayDate, Integer petrolPumpId);


    @Query(value = """
    SELECT * FROM sale
    WHERE petrol_pump_id = :petrolPumpId
    AND sale_date LIKE CONCAT(:saleDate, '%')
""", nativeQuery = true)
    List<Sale> findBySaleDateAndPetrolPumpId(String saleDate, Integer petrolPumpId);

    boolean existsByFuelTypeAndSaleDate(String fuelType, String formattedTodayDate);

    Optional<Sale> findByFuelTypeAndSaleDate(String fuelType, String formattedTodayDate);

    List<Sale> findAllByFuelTypeAndPetrolPumpIdAndSaleDate(String fuelType, Integer petrolPumpId, String saleDate);

    @Query("select s from Sale s where s.saleDate LIKE CONCAT(:date, '%')")
    List<Sale> findBySaleDate(String date);

    @Query("SELECT s FROM Sale s WHERE s.createdTime BETWEEN :startDate AND :endDate AND s.petrolPumpId = :pumpId")
    List<Sale> getRecordsByCreatedTimeAndPumpId(LocalDateTime startDate, LocalDateTime endDate, Integer pumpId);

    List<Sale> findByPetrolPumpIdAndSaleDateBetween(Integer petrolPumpId, String startDate, String endDate);

    List<Sale> findByPetrolPumpIdAndCreatedTimeBetween(Integer petrolPumpId, LocalDateTime localDateTime, LocalDateTime localDateTime1);
}
