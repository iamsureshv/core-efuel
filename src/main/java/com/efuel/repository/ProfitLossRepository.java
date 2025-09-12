package com.efuel.repository;

import com.efuel.model.ProfitLoss;
import com.efuel.response.ProfitAndLossResponse;
import com.efuel.response.ProfitLossExcelResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface ProfitLossRepository extends JpaRepository<ProfitLoss, Integer> {

    @Query("SELECT DISTINCT p.monthYear FROM ProfitLoss p WHERE p.petrolPumpId = :petrolPumpId AND p.monthYear IN :monthYears ORDER BY p.monthYear DESC")
    List<String> findExistingMonthYears(@Param("petrolPumpId") Integer petrolPumpId, @Param("monthYears") List<String> monthYears);

//    //TODO
////    @Query("Select new com.efuel.response.ProfitAndLossResponse(pl.id, pld.fuelType, pld.salesVolume, pld.salesMargin, pld.dealerMargin, pl.expense, pl.profitAndLoss, null) " +
////            "FROM ProfitLoss pl " +
////            "Left join ProfitLossData pld on pld.profitLossId = pl.id" +
////            "WHERE pl.monthYear = :monthYear")
////    List<ProfitAndLossResponse> findByMonthYear(@Param("monthYear") String monthYear);
//
//
//
//
//
//
////    @Query("""
////    SELECT new com.efuel.response.ProfitAndLossResponse(
////        null,
////        p.fuelType,
////        p.salesVolume,
////        p.stockVolume,
////        p.salesMargin,
////        p.dealerMargin,
////        p.expense,
////        p.profitAndLoss,
////        p.submitDate
////    )
////    FROM ProfitLoss p
////    WHERE p.petrolPumpId = :petrolPumpId
////      AND p.submitDate BETWEEN :startDate AND :endDate
////    """)
////    List<ProfitAndLossResponse> fetchProfitLossDataForExport(
////            @Param("petrolPumpId") Integer petrolPumpId,
////            @Param("startDate") String startDate,
////            @Param("endDate") String endDate
////    );


//    @Query("""
//            SELECT new com.efuel.response.ProfitAndLossResponse(
//            pl.id,
//            pl.dealerMargin,
//            pl.profitAndLoss,
//            pl.miscellaneous,
//            pl.totalFuelRevenue,
//            pl.totalNonFuelRevenue,
//            pl.totalExpense,
//            null,
//            null,
//            null
//        )
//        FROM ProfitLoss pl
//        WHERE pl.petrolPumpId = :petrolPumpId AND pl.monthYear = :monthYear
//    """)
//        ProfitAndLossResponse getProfitAndLoss(@Param("petrolPumpId") Integer petrolPumpId, @Param("monthYear") String monthYear);

@Query(value = """
        SELECT
            pl.id,
            pl.dealer_margin AS dealerMargin,
            pl.profit_and_loss AS profitAndLoss,
            pl.miscellaneous,
            pl.total_fuel_revenue AS totalFuelRevenue,
            pl.total_non_fuel_revenue AS totalNonFuelRevenue,
            pl.total_expense AS totalExpense,
            COALESCE(
                (SELECT json_agg(json_build_object(
                    'id', fr.id,
                    'fuelType', fr.fue_type,
                    'saleVolume', fr.sales_volume,
                    'sellerMargin', fr.sales_margin
                )) 
                FROM fuel_revenue fr 
                WHERE fr.profit_loss_id = pl.id), '[]'
            ) AS fuelResponseForProfitLosses,
            COALESCE(
                (SELECT json_agg(json_build_object(
                    'id', nf.id,
                    'productCategory', nf.product_type,
                    'totalPrice', nf.amount
                )) 
                FROM non_fuel_revenue nf 
                WHERE nf.profit_loss_id = pl.id), '[]'
            ) AS nonFuelResponseForProfitLosses,
            COALESCE(
                (SELECT json_agg(json_build_object(
                    'id', ex.id,
                    'expenseType', ex.expense_type,
                    'totalAmount', ex.expense_amount
                )) 
                FROM profit_loss_expense ex 
                WHERE ex.profit_loss_id = pl.id), '[]'
            ) AS expenseResponseForProfitLosses
        FROM profit_and_loss pl
        WHERE pl.petrol_pump_id = :petrolPumpId
          AND pl.month_year = :monthYear
        """, nativeQuery = true)
Map<String, Object> getProfitAndLossNative(@Param("petrolPumpId") Integer petrolPumpId,
                                           @Param("monthYear") String monthYear);

    @Query(value = """
    SELECT p.month_year AS monthYear,
           p.profit_and_loss AS profitAndLoss,
           p.total_expense AS totalExpense,
           p.total_fuel_revenue AS totalFuelRevenue,
           p.total_non_fuel_revenue AS totalNonFuelRevenue
    FROM profit_and_loss p
    WHERE p.petrol_pump_id = :petrolPumpId
      AND to_timestamp(p.month_year, 'FMMonth-YYYY') 
          BETWEEN to_timestamp(:startMonthYear, 'FMMonth-YYYY') 
          AND to_timestamp(:endMonthYear, 'FMMonth-YYYY')
    ORDER BY to_timestamp(p.month_year, 'FMMonth-YYYY')
    """, nativeQuery = true)
    List<Object[]> findProfitLossBetweenMonthYearNative(
            @Param("startMonthYear") String startMonthYear,
            @Param("endMonthYear") String endMonthYear,
            @Param("petrolPumpId") Integer petrolPumpId);




    ProfitLoss findByPetrolPumpIdAndMonthYear(Integer petrolPumpId, String monthYear);

    @Query("SELECT p.monthYear FROM ProfitLoss p WHERE p.petrolPumpId = :petrolPumpId")
    List<String> findMonthYearsByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT p FROM ProfitLoss p WHERE p.petrolPumpId = :petrolPumpId AND p.monthYear IN :monthYears")
    List<ProfitLoss> findByPetrolPumpIdAndMonthYearIn(@Param("petrolPumpId") Integer petrolPumpId, @Param("monthYears") List<String> monthYears);

    @Query("SELECT p FROM ProfitLoss p WHERE p.petrolPumpId = :petrolPumpId AND p.monthYear LIKE %:year")
    List<ProfitLoss> findByPetrolPumpIdAndYear(@Param("petrolPumpId") Integer petrolPumpId, @Param("year") String year);

}
