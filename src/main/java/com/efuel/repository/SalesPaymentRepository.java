package com.efuel.repository;

import com.efuel.model.SalesPayment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface SalesPaymentRepository extends JpaRepository<SalesPayment,Integer> {
    @Query("SELECT p FROM SalesPayment p WHERE p.petrolPumpId = :petrolPumpId AND p.date LIKE CONCAT(:date, '%')")
    List<SalesPayment> findByPetrolPumpIdAndDate(@Param("petrolPumpId")Integer petrolPumpId,@Param("date") String date);

    Optional<SalesPayment> findBySalesCalculationIdAndPaymentType(Integer salesCalculationId, String paymentType);

    @Query("SELECT SUM(p.amount) FROM SalesPayment p WHERE p.petrolPumpId = :petrolPumpId AND p.date LIKE CONCAT(:date, '%')")
    Double findTotalByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                          @Param("date") String date);

    @Query(value = """
    SELECT TO_DATE(TO_TIMESTAMP(p.created_time, 'DD-MM-YYYY HH24:MI')::TEXT, 'YYYY-MM-DD'), COALESCE(SUM(p.amount), 0)
    FROM sales_payment p
    WHERE p.petrol_pump_id = :petrolPumpId
      AND TO_DATE(TO_TIMESTAMP(p.created_time, 'DD-MM-YYYY HH24:MI')::TEXT, 'YYYY-MM-DD') IN :dates
      AND LOWER(p.payment_type) = 'online payment'
    GROUP BY TO_DATE(TO_TIMESTAMP(p.created_time, 'DD-MM-YYYY HH24:MI')::TEXT, 'YYYY-MM-DD')
    """, nativeQuery = true)
    List<Object[]> findOnlinePaymentsForDates(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("dates") List<LocalDate> dates);

    @Query("SELECT COALESCE(SUM(p.carryForward), 0) FROM SalesPayment p WHERE p.petrolPumpId = :petrolPumpId AND p.date LIKE CONCAT(:date, '%')")
    Double findCarryForwardByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                                 @Param("date") String date);
}
