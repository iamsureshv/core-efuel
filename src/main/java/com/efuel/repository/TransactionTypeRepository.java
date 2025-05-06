package com.efuel.repository;

import com.efuel.model.TransactionType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TransactionTypeRepository extends JpaRepository<TransactionType, Integer> {

    List<TransactionType> findByPetrolPumpId(Integer petrolPumpId);
}
