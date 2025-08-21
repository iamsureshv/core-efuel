package com.efuel.repository;

import com.efuel.model.CreditAmount;
import com.efuel.response.CreditDashboardResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.Set;

public interface CreditAmountRepository extends JpaRepository<CreditAmount,Integer> {

    Optional<CreditAmount> findTopByCustomerIdAndStatusOrderByCreatedDateDesc(Integer customerId, String pending);


    Optional<CreditAmount> findTopByCustomerIdAndPetrolPumpIdOrderByUpdatedDateDesc(Integer customerId, Integer petrolPumpId);

    @Query("SELECT new com.efuel.response.CreditDashboardResponse(c.name, SUM(cr.totalCreditGivenAmount), MAX(cr.createdDate)) " +
            "FROM Customer c JOIN CreditAmount cr ON c.id = cr.customerId " +
            "WHERE cr.petrolPumpId = :petrolPumpId " +
            "GROUP BY c.name")
    List<CreditDashboardResponse> findCreditsByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query(value = """
    SELECT 
        EXTRACT(YEAR FROM ca.created_date) AS year,
        EXTRACT(MONTH FROM ca.created_date) AS month,
        SUM(ca.credit_given_amount) AS total_amount
    FROM 
        credit_amount ca
    WHERE 
        ca.petrol_pump_id = :petrolPumpId 
        AND ca.created_date >= :sixMonthsAgo
    GROUP BY 
        EXTRACT(YEAR FROM ca.created_date), EXTRACT(MONTH FROM ca.created_date)
    ORDER BY 
        EXTRACT(YEAR FROM ca.created_date), EXTRACT(MONTH FROM ca.created_date)
    """, nativeQuery = true)
    List<Object[]> findMonthWiseCredits(@Param("petrolPumpId") Integer petrolPumpId,
                                        @Param("sixMonthsAgo") LocalDate sixMonthsAgo);


    List<CreditAmount> findByCustomerIdAndPetrolPumpIdIn(Integer customerId, Set<Integer> petrolPumpIds);
}
