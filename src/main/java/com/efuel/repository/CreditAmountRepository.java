package com.efuel.repository;

import com.efuel.model.CreditAmount;
import com.efuel.response.CreditDashboardResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface CreditAmountRepository extends JpaRepository<CreditAmount,Integer> {

    Optional<CreditAmount> findTopByCustomerIdAndStatusOrderByCreatedDateDesc(Integer customerId, String pending);


    Optional<CreditAmount> findTopByCustomerIdAndPetrolPumpIdOrderByUpdatedDateDesc(Integer customerId, Integer petrolPumpId);

    @Query("SELECT new com.efuel.response.CreditDashboardResponse(c.name, SUM(cr.totalCreditGivenAmount)) " +
            "FROM Customer c JOIN CreditAmount cr ON c.id = cr.customerId " +
            "WHERE cr.petrolPumpId = :petrolPumpId GROUP BY c.name")
    List<CreditDashboardResponse> findCreditsByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);
}
