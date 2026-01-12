package com.efuel.repository;

import com.efuel.model.FuelApproval;
import com.efuel.response.PendingFuelApprovalResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FuelApprovalRepository extends JpaRepository<FuelApproval, Integer> {

    @Query("SELECT f FROM FuelApproval f WHERE f.fuelType = :fuelType AND f.petrolPumpId = :petrolPumpId AND f.status = 'Pending'")
    FuelApproval findByFuelTypeAndPetrolPumpIdAndStatusPending(@Param("petrolPumpId") Integer petrolPumpId, @Param("fuelType") String fuelType);

    @Query("SELECT f FROM FuelApproval f WHERE f.petrolPumpId = :petrolPumpId AND f.status = 'Pending'")
    List<FuelApproval> findByPetrolPumpIdAndStatusPending(Integer petrolPumpId);

    @Query("SELECT new com.efuel.response.PendingFuelApprovalResponse(" +
            "f.id, f.fuelType, fdt.price, f.price, f.petrolPumpId, f.status, f.remark, u.fullName, f.date) " +
            "FROM FuelApproval f " +
            "LEFT JOIN User u ON u.id = f.userId " +
            "LEFT JOIN FuelDetailsTable fdt ON fdt.fuelType = f.fuelType AND fdt.petrolPumpId = f.petrolPumpId " +
            "WHERE f.petrolPumpId = :petrolPumpId AND f.status = 'Pending'")
    List<PendingFuelApprovalResponse> getPendingFuelApproval(@Param("petrolPumpId") Integer petrolPumpId);
}
