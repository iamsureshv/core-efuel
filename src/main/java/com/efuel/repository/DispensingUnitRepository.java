package com.efuel.repository;

import com.efuel.model.DispensingUnit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface DispensingUnitRepository extends JpaRepository<DispensingUnit, Integer> {
}
