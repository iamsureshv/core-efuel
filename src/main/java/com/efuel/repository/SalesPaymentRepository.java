package com.efuel.repository;

import com.efuel.model.Payment;
import com.efuel.model.SalesPayment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface SalesPaymentRepository extends JpaRepository<SalesPayment,Integer> {
    @Query("SELECT p FROM SalesPayment p WHERE p.petrolPumpId = :petrolPumpId AND p.createdTime LIKE CONCAT(:date, '%')")
    List<SalesPayment> findByPetrolPumpIdAndCreatedTime(@Param("petrolPumpId")Integer petrolPumpId,@Param("date") String date);

    Optional<SalesPayment> findBySalesCalculationIdAndPaymentType(Integer salesCalculationId, String paymentType);

    @Query("SELECT SUM(p.amount) FROM SalesPayment p WHERE p.petrolPumpId = :petrolPumpId AND p.createdTime LIKE CONCAT(:date, '%')")
    Double findTotalByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                          @Param("date") String date);

}
