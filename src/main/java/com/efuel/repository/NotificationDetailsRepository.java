package com.efuel.repository;

import com.efuel.model.NotificationDetails;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface NotificationDetailsRepository extends JpaRepository<NotificationDetails,Integer> {
    List<NotificationDetails> findByPetrolPumpIdOrderByCreatedTimeDesc(Integer petrolPumpId);
}
