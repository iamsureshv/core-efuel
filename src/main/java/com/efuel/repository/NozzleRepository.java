package com.efuel.repository;

import com.efuel.model.Nozzle;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface NozzleRepository extends JpaRepository<Nozzle, Integer> {
}
