package com.efuel.repository;

import com.efuel.model.NotificationDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface NotificationDetailsRepository extends JpaRepository<NotificationDetails,Integer> {
    List<NotificationDetails> findByPetrolPumpIdOrderByCreatedTimeDesc(Integer petrolPumpId);

    @Query("SELECT nd FROM NotificationDetails nd WHERE nd.id IN :ids AND nd.petrolPumpId = :petrolPumpId")
    List<NotificationDetails> findByIdsAndPetrolPumpId(
            @Param("ids") List<Integer> ids,
            @Param("petrolPumpId") Integer petrolPumpId
    );
}
