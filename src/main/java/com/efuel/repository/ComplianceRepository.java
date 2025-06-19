package com.efuel.repository;

import com.efuel.model.Compliance;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Set;

@Repository
public interface ComplianceRepository extends JpaRepository<Compliance, Integer> {

    @Query("select c.complianceDate from Compliance c where c.petrolPumpId = :petrolPumpId")
    Set<String> findDatesByPetrolPumpId(Integer petrolPumpId);

    @Query("select c from Compliance c where c.complianceDate LIKE CONCAT(:date, '%') AND c.petrolPumpId = :petrolPumpId")
    Compliance findByComplianceDateAndPetrolPumpId(@Param("date") String date, @Param("petrolPumpId") Integer petrolPumpId);
}
