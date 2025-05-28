package com.efuel.repository;

import com.efuel.model.NonFuelRevenue;
import com.efuel.response.NonFuelResponseForProfitLoss;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface NonFuelRevenueRepository extends JpaRepository<NonFuelRevenue, Integer> {

    @Query("""
    SELECT new com.efuel.response.NonFuelResponseForProfitLoss(
        nfr.id,
        nfr.productType,
        nfr.amount
    )
    FROM NonFuelRevenue nfr
    WHERE nfr.profitLossId = :profitLossId
""")
    List<NonFuelResponseForProfitLoss> findByProfitLossId(@Param("profitLossId") Integer profitLossId);

}
