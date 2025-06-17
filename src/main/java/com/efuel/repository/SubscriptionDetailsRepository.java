package com.efuel.repository;

import com.amazonaws.services.sns.model.Subscription;
import com.efuel.model.SubscriptionDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface SubscriptionDetailsRepository extends JpaRepository<SubscriptionDetails,Integer> {
    Optional<SubscriptionDetails> findByPetrolPumpId(Integer petrolPumpId);


    @Query("SELECT s.subscriptionEndDate FROM SubscriptionDetails s WHERE s.petrolPumpId = :petrolPumpId ORDER BY s.id DESC")
    String findSubscriptionEndDateByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

}

