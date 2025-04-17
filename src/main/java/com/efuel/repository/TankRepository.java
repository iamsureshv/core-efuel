package com.efuel.repository;

import com.efuel.model.Tank;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TankRepository extends JpaRepository<Tank, Integer> {


    List<Tank> findByPetrolPumpIdAndFuelType(Integer petrolPumpId, String fuelType);
}
