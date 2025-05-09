package com.efuel.repository;

import com.efuel.model.ProfitLoss;
import com.efuel.response.ProfitAndLossResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Set;

@Repository
public interface ProfitLossRepository extends JpaRepository<ProfitLoss, Integer> {

    @Query("SELECT DISTINCT p.monthYear FROM ProfitLoss p WHERE p.petrolPumpId = :petrolPumpId AND p.monthYear IN :monthYears ORDER BY p.monthYear DESC")
    List<String> findExistingMonthYears(@Param("petrolPumpId") Integer petrolPumpId, @Param("monthYears") List<String> monthYears);

    @Query("Select new com.efuel.response.ProfitAndLossResponse(pl.id, pl.fuelType, pl.salesVolume, pl.stockVolume, pl.salesMargin, pl.dealerMargin, pl.expense, pl.profitAndLoss) " +
            "FROM ProfitLoss pl " +
            "WHERE pl.monthYear = :monthYear")
    List<ProfitAndLossResponse> findByMonthYear(@Param("monthYear") String monthYear);
}
