package com.efuel.repository;

import com.efuel.model.ReportPetrolPump;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface ReportPetrolPumpRepository extends JpaRepository<ReportPetrolPump,Integer> {

    boolean existsByPetrolPumpIdAndReportId(Integer petrolPumpId, Integer id);
}
