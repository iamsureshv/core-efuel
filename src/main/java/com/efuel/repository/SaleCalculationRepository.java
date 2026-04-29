package com.efuel.repository;

import com.efuel.model.SaleCalculation;
import com.efuel.model.SalesCalculation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public interface SaleCalculationRepository extends JpaRepository<SaleCalculation , Integer> {

    @Query(value = "SELECT * FROM sales_calculations " +
            "WHERE to_date(stored_date, 'DD-MM-YYYY') >= CURRENT_DATE - INTERVAL '12 MONTH' " +
            "AND petrolpump_id = :petrolPumpId", nativeQuery = true)
    List<SaleCalculation> findLastSixMonthsDataByPetrolPump(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("SELECT s FROM SaleCalculation s " +
            "WHERE s.petrolPumpId = :petrolPumpId " +
            "AND s.storedDate LIKE CONCAT(:storedDate, '%')")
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

    @Query("SELECT s.closingBalance FROM SaleCalculation s WHERE s.petrolPumpId = :pumpId AND s.status = :status AND s.storedDate LIKE CONCAT(:storedDate, '%')")
    Double findClosingBalanceByPumpIdAndDate(
            @Param("pumpId") Integer pumpId,
            @Param("storedDate") String storedDate,
            @Param("status") String status
    );

    @Query("SELECT s FROM SaleCalculation s WHERE s.petrolPumpId = :petrolPumpId AND LOWER(s.status) = 'approved' ORDER BY s.id DESC LIMIT 1")
    SaleCalculation findLatestSaleCalculationByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT s FROM SaleCalculation s WHERE s.petrolPumpId = :pumpId AND s.storedDate LIKE CONCAT(:date, '%')")
    Optional<SaleCalculation> findByPetrolPumpIdAndStoredDateLike(@Param("pumpId") Integer pumpId, @Param("date") String date);

    @Query(value = """
                SELECT 
                    TO_DATE(s.stored_date, 'DD-MM-YYYY') AS storedDate,
                    COALESCE(s.closing_balance, 0) AS closingBalance
                FROM sales_calculations s
                WHERE s.petrolpump_id = :petrolPumpId
                  AND TO_DATE(s.stored_date, 'DD-MM-YYYY') IN :dates
                  AND LOWER(s.status) = 'approved'
            """, nativeQuery = true)
    List<Object[]> findClosingBalanceForDates(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("dates") List<LocalDate> dates);


    @Query(value = """
                SELECT 
                    TO_DATE(s.stored_date, 'DD-MM-YYYY') AS storedDate,
                    COALESCE(s.opening_balance, 0) AS openingBalance
                FROM sales_calculations s
                WHERE s.petrolpump_id = :petrolPumpId
                  AND TO_DATE(s.stored_date, 'DD-MM-YYYY') IN :dates
                  AND LOWER(s.status) = 'approved'
            """, nativeQuery = true)
    List<Object[]> findOpeningBalanceForDates(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("dates") List<LocalDate> dates);

//    @Query(value = "SELECT c.closing_balance FROM sales_calculations c " +
//            "WHERE c.petrolpump_id = :pumpId AND c.status = :status AND c.stored_date < :inputDate " +
//            "ORDER BY c.stored_date DESC LIMIT 1", nativeQuery = true)
@Query(value = "SELECT c.closing_balance FROM sales_calculations c " +
        "WHERE c.petrolpump_id = :pumpId " +
        "  AND c.status = :status " +
        "  AND to_timestamp(c.stored_date, 'DD-MM-YYYY HH24:MI') < to_timestamp(:inputDate, 'DD-MM-YYYY HH24:MI') " +
        "ORDER BY to_timestamp(c.stored_date, 'DD-MM-YYYY HH24:MI') DESC LIMIT 1",
        nativeQuery = true)
    Double findLatestClosingBalanceBeforeDate(@Param("pumpId") Integer pumpId,
                                              @Param("inputDate") String inputDate,
                                              @Param("status") String status);


    @Query("SELECT s.closingBalance FROM SaleCalculation s " +
            "WHERE s.petrolPumpId = :petrolPumpId " +
            "AND s.storedDate < :storedDate " +
            "ORDER BY s.storedDate DESC")
    List<Double> findPreviousClosingBalance(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("storedDate") String storedDate);

    @Query(value = """
    SELECT sc.closingBalance 
    FROM SaleCalculation sc
    WHERE sc.petrolPumpId = :petrolPumpId
      AND sc.storedDate LIKE CONCAT(:dateStr, '%')
""")
    Double findClosingBalanceByDate(@Param("petrolPumpId") Integer petrolPumpId,
                                    @Param("dateStr") String dateStr);


    @Query("""
    SELECT s FROM SaleCalculation s
    WHERE s.petrolPumpId = :petrolPumpId
      AND s.storedDate LIKE CONCAT(:expenseDate, '%')
      AND LOWER(s.status) = 'approved'
    """)
    SaleCalculation findByPatrolPumpIdAndDate(Integer petrolPumpId, String expenseDate);

    @Query(value = """
        SELECT closing_balance
        FROM sales_calculations
        WHERE petrolpump_id = :pumpId
        AND status IN ('Approved', 'Pending')
        ORDER BY to_timestamp(stored_date, 'DD-MM-YYYY HH24:MI') DESC
        LIMIT 1
        """, nativeQuery = true)
    Double findLatestClosingBalance(Integer pumpId);

    @Query("SELECT s.openingBalance FROM SaleCalculation s " +
            "WHERE s.petrolPumpId = :petrolPumpId " +
            "AND s.storedDate LIKE CONCAT(:storedDate, '%')")
    Double findTodayOpeningBalance(Integer petrolPumpId, String storedDate);

    @Query("""
    SELECT CASE 
        WHEN COUNT(s) > 0 THEN true 
        ELSE false 
    END
    FROM SaleCalculation s
    WHERE s.petrolPumpId = :petrolPumpId
""")
    Boolean existsSaleClosingBalanceByPumpId(Integer petrolPumpId);


    SaleCalculation findTopByPetrolPumpIdOrderByIdDesc(Integer petrolPumpId);
}

