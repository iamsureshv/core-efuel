package com.efuel.repository;

import com.efuel.model.PetrolPump;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface PetrolPumpRepository extends JpaRepository<PetrolPump, Integer> {

	@Query("SELECT p.companyEmail FROM PetrolPump p WHERE p.companyEmail IN :emails")
	List<String> findExistingPumpEmails(@Param("emails") List<String> emails);

  	String findPetrolPumpNameById(Integer petrolPumpId);

	@Query("SELECT p.id FROM PetrolPump p WHERE p.id = :petrolPumpId")
	List<Integer> findPumpNumbersByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

}
