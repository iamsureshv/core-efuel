package com.efuel.repository;

import com.efuel.model.PurchaseDetails;
import com.efuel.model.Sale;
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
    SELECT * FROM sale
    WHERE petrol_pump_id = :petrolPumpId
    AND sale_date LIKE CONCAT(:saleDate, '%')
    AND fuel_type = :fuelType
""", nativeQuery = true)
    Sale findByPetrolPumpIdAndCreatedDate(@Param("petrolPumpId") Integer petrolPumpId, @Param("saleDate") String saleDate,  @Param("fuelType") String fuelType);

    @Query("SELECT new com.efuel.response.SaleDateWithUserResponse(s.saleDate, s.user.fullName) FROM Sale s WHERE s.petrolPumpId = :petrolPumpId")
    Set<SaleDateWithUserResponse> getAllFuelSoldDatesWithUserName(@Param("petrolPumpId") Integer petrolPumpId);


    boolean existsByFuelTypeAndSaleDateAndPetrolPumpId(String fuelType, String todayDate, Integer petrolPumpId);


    @Query(value = """
    SELECT * FROM sale
    WHERE petrol_pump_id = :petrolPumpId
    AND sale_date LIKE CONCAT(:saleDate, '%')
""", nativeQuery = true)
    List<Sale> findBySaleDateAndPetrolPumpId(String saleDate, Integer petrolPumpId);


    List<Sale> findAllBySaleDateAndFuelTypeAndPetrolPumpId(String saleDate, String fuelType, Integer petrolPumpId);


//    List<PurchaseDetails> getRecordsByCreatedDate(LocalDateTime startDateTime, LocalDateTime endDateTime);
}
