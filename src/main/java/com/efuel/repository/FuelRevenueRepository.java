package com.efuel.repository;

import com.efuel.model.FuelRevenue;
import com.efuel.response.FuelResponseForProfitLoss;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FuelRevenueRepository extends JpaRepository<FuelRevenue, Integer> {
    @Query("""
    SELECT new com.efuel.response.FuelResponseForProfitLoss(
        fr.id,
        fr.fuelType,
        fr.salesVolume,
        fr.salesMargin
    )
    FROM FuelRevenue fr
    WHERE fr.profitLossId = :profitLossId
""")
    List<FuelResponseForProfitLoss> findByProfitLossId(@Param("profitLossId") Integer profitLossId);}
