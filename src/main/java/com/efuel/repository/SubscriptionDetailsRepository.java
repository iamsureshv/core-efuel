package com.efuel.repository;

import com.amazonaws.services.sns.model.Subscription;
import com.efuel.model.SubscriptionDetails;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface SubscriptionDetailsRepository extends JpaRepository<SubscriptionDetails,Integer> {
    Optional<SubscriptionDetails> findByPetrolPumpId(Integer petrolPumpId);
}

