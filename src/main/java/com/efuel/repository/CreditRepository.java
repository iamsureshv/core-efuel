package com.efuel.repository;

import com.efuel.model.CreditDetails;
import com.efuel.model.CreditRequestType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface CreditRepository extends JpaRepository<CreditDetails,Integer> {

    Optional<CreditDetails> findByIdAndCreditRequestType(Integer id, CreditRequestType creditRequestType);
}