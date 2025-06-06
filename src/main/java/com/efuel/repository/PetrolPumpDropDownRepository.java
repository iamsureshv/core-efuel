package com.efuel.repository;

import com.efuel.model.PetrolPumpDropDown;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface PetrolPumpDropDownRepository extends JpaRepository<PetrolPumpDropDown,Integer> {

    @Query("SELECT p FROM PetrolPumpDropDown p WHERE p.key = :key AND p.petrolPumpId = :petrolPumpId")
    Optional<PetrolPumpDropDown> findByKeyAndPetrolPumpId(@Param("key") String key, @Param("petrolPumpId") Integer petrolPumpId);
}
