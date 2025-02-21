package com.efuel.repository;

import com.efuel.model.CreditDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface CreditRepository extends JpaRepository<CreditDetails,Integer> {

}
