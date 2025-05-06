package com.efuel.repository;

import com.efuel.constants.EfuelConstants;
import com.efuel.model.Payment;
import com.efuel.response.CreditPaymentResponse;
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



}
