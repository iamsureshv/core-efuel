package com.efuel.repository;

import com.efuel.model.PetrolPump;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PetrolPumpRepository extends JpaRepository<PetrolPump, Integer> {
}
