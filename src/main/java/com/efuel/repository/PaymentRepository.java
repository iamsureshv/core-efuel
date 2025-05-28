package com.efuel.repository;

import com.efuel.constants.EfuelConstants;
import com.efuel.model.Payment;
import com.efuel.response.*;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface PaymentRepository extends JpaRepository<Payment, Integer> {


    @Query("SELECT new com.efuel.response.CreditPaymentResponse(c.name, p.amount) " +
            "FROM Payment p " +
            "JOIN Customer c ON p.creditCustomerId = c.id " +
            "WHERE p.status = 'Approved' AND p.date = :date AND p.petrolPumpId = :petrolPumpId")
    List<CreditPaymentResponse> getApprovedPaymentsByDate(@Param("date") String date, @Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT SUM(p.amount) " +
            "FROM Payment p " +
            "JOIN Customer c ON p.creditCustomerId = c.id " +
            "WHERE p.status = 'Approved' AND p.date = :date AND p.petrolPumpId = :petrolPumpId")
    Double getSaleApprovedPaymentsByDate(@Param("date") String date, @Param("petrolPumpId") Integer petrolPumpId);

//    Optional<Payment> findBySalesCalculationIdAndPaymentType(Integer salesCalculationId, String paymentType);

    @Query("""
    SELECT new com.efuel.response.PaymentReportResponse(
        u.fullName,
        p.amount,
        p.date,
        p.paymentType,
        p.transactionNumber,
        p.remark,
        FUNCTION('TO_CHAR', FUNCTION('TO_DATE', p.date, 'DD-MM-YYYY'), 'FMMonth-YYYY')
    )
    FROM Payment p
    JOIN User u ON u.id = p.userId
    WHERE p.petrolPumpId = :petrolPumpId
    AND p.creditCustomerId = :creditCustomerId
    AND FUNCTION('TO_DATE', p.date, 'DD-MM-YYYY') >= FUNCTION('TO_DATE', :fromDate, 'DD-MM-YYYY')
    ORDER BY FUNCTION('TO_DATE', p.date, 'DD-MM-YYYY') DESC
""")
    List<PaymentReportResponse> getLast6MonthsPaymentReport(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("creditCustomerId") Integer creditCustomerId,
            @Param("fromDate") String fromDate
    );


    @Query("SELECT new com.efuel.response.PaymentDashboardResponse(c.name, SUM(p.amount)) " +
            "FROM Customer c JOIN Payment p ON c.id = p.creditCustomerId " +
            "WHERE p.petrolPumpId = :petrolPumpId GROUP BY c.name")
    List<PaymentDashboardResponse> findPaymentsByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("""
            Select new com.efuel.response.CreditPaymentCustomerResponse(
            p.id,
            c.name,
            u.fullName,
            p.amount,
            p.date,
            p.paymentType,
            p.transactionNumber
            )
            From Payment p
            Left join Customer c on c.id = p.creditCustomerId
            Left Join User u on u.id = p.userId
            Where p.petrolPumpId = :petrolPumpId And p.status = 'Pending'
            """)
    List<CreditPaymentCustomerResponse> getAllPendingCreditPayment(@Param("petrolPumpId") Integer petrolPumpId);
}
