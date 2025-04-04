package com.efuel.repository;

import com.efuel.model.VehicleDetails;
import org.springframework.data.jpa.repository.JpaRepository;

public interface VehicleRepository extends JpaRepository<VehicleDetails,Integer> {
}
