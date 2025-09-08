package com.efuel.repository;

import com.efuel.model.VehicleDetailsTable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface VehicleDetailsTableRepository extends JpaRepository<VehicleDetailsTable,Integer> {
    List<VehicleDetailsTable> findByCustomerId(Integer customerId);
}
