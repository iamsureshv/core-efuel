package com.efuel.repository;

import com.efuel.model.PetrolPumpEmployee;

import java.util.List;
import java.util.Optional;
import java.util.Set;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PetrolPumpEmployeeRepository extends JpaRepository<PetrolPumpEmployee, Integer> {
	Optional<PetrolPumpEmployee> findByEmployeeId(Integer employeeId);

    List<PetrolPumpEmployee> findByEmployeeIdIn(Set<Integer> employeeIds);
}
