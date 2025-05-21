package com.efuel.repository;

import com.efuel.model.CreditAmount;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface CreditAmountRepository extends JpaRepository<CreditAmount,Integer> {

    Optional<CreditAmount> findTopByCustomerIdAndStatusOrderByCreatedDateDesc(Integer customerId, String pending);


    Optional<CreditAmount> findTopByCustomerIdAndPetrolPumpIdOrderByUpdatedDateDesc(Integer customerId, Integer petrolPumpId);
}
