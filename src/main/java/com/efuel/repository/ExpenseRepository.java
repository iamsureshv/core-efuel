package com.efuel.repository;

import com.efuel.model.ExpenseDetails;
import com.efuel.response.DGFuelingResponse;
import com.efuel.response.ExpenseDetailsResponse;
import com.efuel.response.ExpenseResponseForProfitLoss;
import com.efuel.response.OtherExpenseResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;

public interface ExpenseRepository extends JpaRepository<ExpenseDetails,Integer> {
    @Query("SELECT new com.efuel.response.DGFuelingResponse(e.createdTime, u.fullName, e.id) " +
            "FROM ExpenseDetails e JOIN User u ON e.userId = u.id")
    List<DGFuelingResponse> findAllDGFuelings();

    @Query("SELECT e FROM ExpenseDetails e WHERE LOWER(e.expenseType) = 'others' AND e.isActive = 'ACTIVE'")
    List<ExpenseDetails> findAllOtherExpense();


    @Query("SELECT e FROM ExpenseDetails e WHERE LOWER(e.expenseType) = 'dg fuel'")
    List<ExpenseDetails> findAllDGFuelExpenses();


    @Query("""
    SELECT e FROM ExpenseDetails e
    WHERE e.id = :id AND e.petrolPumpId = :petrolPumpId AND e.isActive = 'ACTIVE'
""")
    Optional<ExpenseDetails> findByIdAndPetrolPumpId(@Param("id") Integer id, @Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT e FROM ExpenseDetails e WHERE e.petrolPumpId = :petrolPumpId AND e.isActive = 'ACTIVE' AND e.status = 'Approved' AND e.expenseDate LiKE CONCAT(:expenseDate, '%')")
    List<ExpenseDetails> findByPetrolPumpIdAndExpenseDate(Integer petrolPumpId, String expenseDate);

    @Query(value = """
    SELECT new com.efuel.response.ExpenseDetailsResponse(
        e.id,
        e.expenseType,
        e.title,
        e.totalAmount,
        e.description,
        e.expenseDate,
        null,
        null,
        null,
        null,
        null
    )
    FROM ExpenseDetails e
    WHERE e.petrolPumpId = :petrolPumpId
      AND FUNCTION('TO_DATE', e.expenseDate, 'DD-MM-YYYY')
          BETWEEN FUNCTION('TO_DATE', :startDate, 'DD-MM-YYYY')
          AND FUNCTION('TO_DATE', :endDate, 'DD-MM-YYYY')
      AND e.status = 'Approved'
""")
    List<ExpenseDetailsResponse> findExpensesForExcelAndPdfExport(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("startDate") String startDate,
            @Param("endDate") String endDate
    );


    @Query(value = """
    SELECT new com.efuel.response.ExpenseDetailsResponse(
        e.id,
        e.expenseType,
        e.title,
        e.totalAmount,
        e.description,
        e.expenseDate,
        e.billImage,
        null,
        e.dgFuelReceipt,
        null,
        null
    )
    FROM ExpenseDetails e
    WHERE e.petrolPumpId = :petrolPumpId
      AND FUNCTION('TO_DATE', e.expenseDate, 'DD-MM-YYYY')
          BETWEEN FUNCTION('TO_DATE', :startDate, 'DD-MM-YYYY')
          AND FUNCTION('TO_DATE', :endDate, 'DD-MM-YYYY')
      AND e.status = 'Approved'
""")
    List<ExpenseDetailsResponse> findExpensesForPdfExport(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("startDate") String startDate,
            @Param("endDate") String endDate
    );


    @Query("""
    SELECT new com.efuel.response.ExpenseDetailsResponse(
            e.id,
            e.expenseType,
            e.title,
            e.totalAmount,
            e.description,
            e.expenseDate,
            e.billImage,
            null,
            e.dgFuelReceipt,
            null,
            u.fullName
        )
        FROM ExpenseDetails e
        Left join User u on u.id = e.userId
        WHERE e.petrolPumpId = :petrolPumpId
        AND e.status = 'Pending'
        AND e.isActive = 'ACTIVE'
    """)
    List<ExpenseDetailsResponse> getAllPendingExpense(@Param("petrolPumpId") Integer petrolPumpId);



//    @Query(value = """
//    SELECT e.id, e.title, e.total_amount, e.description, e.expense_date
//    FROM expense_details e
//    WHERE e.petrol_pump_id = :petrolPumpId
//      AND TO_TIMESTAMP(e.expense_date, 'DD-MM-YYYY HH24:MI')
//          BETWEEN TO_TIMESTAMP(:startDate, 'YYYY-MM-DD')
//          AND TO_TIMESTAMP(:endDate, 'YYYY-MM-DD')
//      AND e.status = 'Approved'
//""", nativeQuery = true)
//    List<Object[]> findExpensesForExcelAndPdfExport(
//            @Param("petrolPumpId") Integer petrolPumpId,
//            @Param("startDate") String startDate,  // "2025-05-28"
//            @Param("endDate") String endDate       // "2025-05-30"
//    );

    @Query(value = "SELECT SUM(e.total_amount) FROM expense_details e WHERE e.petrol_pump_id = :petrolPumpId AND e.status= :status AND TO_DATE(e.expense_date, 'DD-MM-YYYY') = TO_DATE(:expenseDate, 'DD-MM-YYYY')", nativeQuery = true)
    Double findTotalByPetrolPumpIdAndExpenseDate(@Param("petrolPumpId") Integer petrolPumpId, @Param("expenseDate") String expenseDate,@Param("status") String status);

    @Query("SELECT e FROM ExpenseDetails e WHERE e.petrolPumpId = :pumpId AND e.expenseType = 'Dg fuel' AND e.expenseDate BETWEEN :start AND :end")
    List<ExpenseDetails> findDGExpenseByPumpAndDate(@Param("pumpId") Integer pumpId, @Param("start") String start, @Param("end") String end);


    @Query("""
    SELECT new com.efuel.response.ExpenseResponseForProfitLoss(
        null,
        e.expenseType,
        SUM(e.totalAmount)
    )
    FROM ExpenseDetails e
    WHERE e.petrolPumpId = :petrolPumpId
      AND e.status = 'Approved'
      AND e.isActive = 'ACTIVE'
      AND FUNCTION('TO_CHAR', FUNCTION('TO_DATE', e.expenseDate, 'DD-MM-YYYY HH24:MI'), 'FMMonth-YYYY') = :monthYear
    GROUP BY e.expenseType
""")
    List<ExpenseResponseForProfitLoss> getMonthlyExpensesByPumpAndMonth(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("monthYear") String monthYear // e.g., "May-2025"
    );


    @Query("SELECT TO_CHAR(e.createdTime, 'Month YYYY'), " +     // row[0] = month (e.g., "May 2025")
            "e.id, u.id, u.fullName, e.volume, e.totalAmount, e.status, " +
            "TO_CHAR(e.createdTime, 'DD-MM-YYYY')," + // row[7] = createdDate (e.g., "28-05-2025")
            "e.rejectionReason " +
            "FROM ExpenseDetails e " +
            "LEFT JOIN User u ON e.userId = u.id " +
            "WHERE e.expenseType = 'Dg fuel' AND e.petrolPumpId = :petrolPumpId " +
            "AND e.isActive = 'ACTIVE' " +
            "ORDER BY e.createdTime ASC")
    List<Object[]> findExpensesGroupedByMonth(@Param("petrolPumpId") Integer petrolPumpId);


    @Query(value = """
    SELECT 
        TO_DATE(e.expense_date, 'DD-MM-YYYY') AS expenseDate,
        COALESCE(SUM(e.total_amount), 0) AS totalAmount
    FROM 
        expense_details e
    WHERE 
        e.petrol_pump_id = :petrolPumpId 
        AND TO_DATE(e.expense_date, 'DD-MM-YYYY') IN :dates
        AND e.status = 'Approved'
    GROUP BY 
        TO_DATE(e.expense_date, 'DD-MM-YYYY')
    """, nativeQuery = true)
    List<Object[]> findExpensesForDates(@Param("petrolPumpId") Integer petrolPumpId,
                                        @Param("dates") List<LocalDate> dates);

    @Query("SELECT new com.efuel.response.OtherExpenseResponse(" +
            "e.title, e.totalAmount, e.status, e.id, e.expenseDate, u.fullName, e.rejectionReason) " +
            "FROM ExpenseDetails e " +
            "LEFT JOIN User u on u.id = e.userId " +
            "WHERE e.petrolPumpId = :petrolPumpId " +
            "AND e.expenseType = :expenseType " +
            "AND e.isActive = 'ACTIVE'")
    List<OtherExpenseResponse> findOtherExpensesByPump(@Param("petrolPumpId") Integer petrolPumpId,
                                                       @Param("expenseType") String expenseType);

    @Query("SELECT new com.efuel.response.ExpenseDetailsResponse(" +
            "e.id, e.expenseType, e.title, e.totalAmount, e.description, e.expenseDate, " +
            "e.billImage, null, e.dgFuelReceipt, null, u.fullName) " +
            "FROM ExpenseDetails e, User u " +
            "WHERE e.userId = u.id " +
            "AND e.id = :id AND e.petrolPumpId = :petrolPumpId AND e.isActive = 'ACTIVE'")
    Optional<ExpenseDetailsResponse> findExpenseDetails(@Param("id") Integer id,
                                                           @Param("petrolPumpId") Integer petrolPumpId);}
