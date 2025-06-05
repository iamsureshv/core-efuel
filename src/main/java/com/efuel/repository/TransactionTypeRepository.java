package com.efuel.repository;

import com.efuel.model.TransactionType;
import com.efuel.response.TransactionTypeResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;

@Repository
public interface TransactionTypeRepository extends JpaRepository<TransactionType, Integer> {

    List<TransactionType> findByPetrolPumpId(Integer petrolPumpId);

    @Query("Select new com.efuel.response.TransactionTypeResponse(t.id, t.paymentType, t.isActive) " +
            "FROM TransactionType t " +
            "WHERE t.petrolPumpId = :petrolPumpId " +
            "ORDER BY t.id ASC")
    List<TransactionTypeResponse> getAllTransactionTypeByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    List<TransactionType> findByPetrolPumpIdAndPaymentTypeIn(Integer petrolPumpId, List<String> paymentTypes);
}
