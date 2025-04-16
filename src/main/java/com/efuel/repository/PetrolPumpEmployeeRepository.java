package com.efuel.repository;

import com.efuel.model.PetrolPumpEmployee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PetrolPumpEmployeeRepository extends JpaRepository<PetrolPumpEmployee, Integer> {
}
