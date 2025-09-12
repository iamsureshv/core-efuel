package com.efuel.repository;

import com.efuel.model.Competitor;
import com.efuel.response.CompetitorResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface CompetitorRepository extends JpaRepository<Competitor, Integer> {

    @Query("SELECT DISTINCT c.competitorName FROM Competitor c WHERE c.petrolPumpId = :petrolPumpId ORDER BY c.competitorName")
    List<String> findCompetitorNameByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
    SELECT new com.efuel.response.CompetitorResponse(
        c.fuel,
        CASE WHEN c.competitorName = :primaryCompetitor THEN CAST(c.totalPurchaseVolume AS double) ELSE 0 END,
        CASE WHEN c.competitorName = :secondaryCompetitor THEN CAST(c.totalPurchaseVolume AS double) ELSE 0 END,
        c.month
    )
    FROM Competitor c
    WHERE c.petrolPumpId = :petrolPumpId
      AND TO_DATE(c.date, 'DD-MM-YYYY') BETWEEN :startDate AND :endDate
      AND (c.competitorName = :primaryCompetitor OR c.competitorName = :secondaryCompetitor)
    ORDER BY TO_DATE('01-' || c.month, 'DD-Month') DESC
""")
    List<CompetitorResponse> getMonthlyCompetitorPerformance(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("primaryCompetitor") String primaryCompetitor,
            @Param("secondaryCompetitor") String secondaryCompetitor,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    List<Competitor> findByCompetitorNameIn(List<String> competitorNames);

    @Query("SELECT c FROM Competitor c WHERE c.petrolPumpId = :petrolPumpId AND c.competitorName = :competitorName AND c.month = :month")
    List<Competitor> findByPumpAndCompetitorAndMonth(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("competitorName") String competitorName,
            @Param("month") String month
    );

    List<Competitor> findByCompetitorNameAndPetrolPumpIdAndMonth(String competitorName, Integer petrolPumpId, String month);
}
