package com.efuel.repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import com.efuel.input.NonFuelSaleDto;
import com.efuel.model.NonFuelSale;
import com.efuel.response.NonFuelResponseForProfitLoss;

@Repository
public interface NonFuelSaleRepository extends JpaRepository<NonFuelSale, Integer> {

//    @Query("select new com.efuel.response.NonFuelSaleResponse(n.id, n.productCategory, n.brand, n.productType, n.uomQty, n.paymentType, n.total) " +
//            "from NonFuelSale n " +
//            "where n.userId = :userId and n.soldDate = :soldDate")
//    List<NonFuelSaleResponse> getAllNonFuelSaleByCustomerAttendantId(@Param("userId") Integer userId, @Param("soldDate") String soldDate);

	@Query("SELECT n FROM NonFuelSale n WHERE (:userId IS NULL OR n.userId = :userId) AND (:petrolPumpId IS NULL OR n.petrolPumpId = :petrolPumpId) AND n.soldDate LIKE CONCAT(:soldDate, '%')")
	List<NonFuelSale> getByUserIdAndSoldDate(@Param("userId") Integer userId,
			@Param("petrolPumpId") Integer petrolPumpId, @Param("soldDate") String soldDate);

	@Query("SELECT n FROM NonFuelSale n WHERE (:petrolPumpId IS NULL OR n.petrolPumpId = :petrolPumpId) AND n.soldDate LIKE CONCAT(:soldDate, '%')")
	List<NonFuelSale> getByPetrolPumpIdAndSoldDate(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("soldDate") String soldDate);

	@Query("select n.soldDate from NonFuelSale n where n.userId = :userId")
	Set<String> getAllSoldDate(@Param("userId") Integer userId);

	@Query("SELECT n FROM NonFuelSale n WHERE n.soldDate LIKE CONCAT(:soldDate, '%')")
	List<NonFuelSale> getBySoldDate(@Param("soldDate") String soldDate);

	@Query("SELECT n FROM NonFuelSale n WHERE n.productType = :productType AND n.productName = :productName AND n.petrolPumpId = :petrolPumpId AND n.soldDate LIKE CONCAT(:soldDate, '%')")
	List<NonFuelSale> findBySoldDateAndProductTypeAndProductNameAndPetrolPumpId(@Param("soldDate") String soldDate,
			@Param("productType") String productType, @Param("productName") String productName,
			@Param("petrolPumpId") Integer petrolPumpId);

	@Query("SELECT n FROM NonFuelSale n WHERE n.petrolPumpId = :pumpId AND n.soldDate BETWEEN :start AND :end")
	List<NonFuelSale> findByPumpAndSoldDateRange(@Param("pumpId") Integer pumpId, @Param("start") String start,
			@Param("end") String end);

//	@Query("SELECT new com.efuel.input.NonFuelSaleDto(n.productCategory, n.productType, n.productName, n.paymentType, n.soldDate, n.uomQty as quantity, n.total) "
//			+ "FROM NonFuelSale n WHERE n.petrolPumpId = :petrolPumpId "
////			+ "AND n.soldDate BETWEEN :startDate AND :endDate")
//+"	AND to_timestamp(n.soldDate, 'DD-MM-YYYY HH24:MI') "
// +"   BETWEEN to_timestamp(:startDate, 'DD-MM-YYYY') "
//  +"      AND to_timestamp(:endDate, 'DD-MM-YYYY')")
//	
	@Query("SELECT new com.efuel.input.NonFuelSaleDto(" +
		       "n.productCategory, " +
		       "n.productType, " +
		       "n.productName, " +
		       "n.paymentType, " +
		       "n.total, " +        // match constructor order
		       "n.soldDate, " +
		       "n.uomQty) " +
		       "FROM NonFuelSale n " +
		       "WHERE n.petrolPumpId = :petrolPumpId " +
		       "AND to_timestamp(n.soldDate, 'DD-MM-YYYY HH24:MI') " +
		       "BETWEEN to_timestamp(:startDate, 'DD-MM-YYYY') " +
		       "AND to_timestamp(:endDate, 'DD-MM-YYYY')")
		List<NonFuelSaleDto> findSummaryByPumpAndSoldDateRange(@Param("petrolPumpId") Integer petrolPumpId,
		                                                       @Param("startDate") String startDate,
		                                                       @Param("endDate") String endDate);

//	List<NonFuelSaleDto> findSummaryByPumpAndSoldDateRange(@Param("petrolPumpId") Integer petrolPumpId,
//			@Param("startDate") String startDate, @Param("endDate") String endDate);

	@Query("SELECT n FROM NonFuelSale n WHERE n.petrolPumpId = :petrolPumpId AND n.soldDate LIKE CONCAT(:soldDate, '%')")
	List<NonFuelSale> findByPetrolPumpIdAndSoldDate(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("soldDate") String soldDate);

	@Query(value = "SELECT SUM(uom_qty) FROM non_fuel_sales " + "WHERE petrol_pump_id = :petrolPumpId "
			+ "AND TO_DATE(sold_date, 'DD-MM-YYYY') >= TO_DATE(:startDate, 'DD-MM-YYYY')", nativeQuery = true)
	Double getNonFuelQty(@Param("petrolPumpId") Integer petrolPumpId, @Param("startDate") String startDate);

	@Query(value = "SELECT TO_CHAR(TO_DATE(sold_date, 'DD-MM-YYYY'), 'YYYY-MM') AS saleMonth, "
			+ "COALESCE(SUM(uom_qty), 0) " + "FROM non_fuel_sales " + "WHERE petrol_pump_id = :petrolPumpId "
			+ "GROUP BY TO_CHAR(TO_DATE(sold_date, 'DD-MM-YYYY'), 'YYYY-MM') "
			+ "ORDER BY saleMonth DESC", nativeQuery = true)
	List<Object[]> getMonthWiseNonFuelSalesQuantity(@Param("petrolPumpId") Integer petrolPumpId);

	@Query(value = "SELECT TO_CHAR(TO_DATE(sold_date, 'DD-MM-YYYY'), 'DD/MM/YYYY') AS saleDate, "
			+ "COALESCE(SUM(uom_qty), 0) " + "FROM non_fuel_sales " + "WHERE petrol_pump_id = :petrolPumpId "
			+ "AND sold_date = :date " + "GROUP BY TO_CHAR(TO_DATE(sold_date, 'DD-MM-YYYY'), 'DD/MM/YYYY') "
			+ "ORDER BY saleDate DESC", nativeQuery = true)
	List<Object[]> getNonFuelSalesQuantityByDate(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("date") String date);

	@Query("""
			    SELECT new com.efuel.response.NonFuelResponseForProfitLoss(
			        null,
			        nfs.productCategory,
			        SUM(nfs.total)
			    )
			    FROM NonFuelSale nfs
			    WHERE nfs.petrolPumpId = :petrolPumpId
			      AND nfs.status = 'Approved'
			      AND FUNCTION('TO_CHAR', FUNCTION('TO_DATE', nfs.soldDate, 'DD-MM-YYYY'), 'FMMonth-YYYY') = :monthYear
			    GROUP BY nfs.productCategory
			""")
	List<NonFuelResponseForProfitLoss> getNonFuelSalesByPumpAndMonth(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("monthYear") String monthYear);

	@Query("SELECT COALESCE(SUM(n.total), 0) FROM NonFuelSale n "
			+ "WHERE n.petrolPumpId = :petrolPumpId AND n.productType = :productType")
	double getTotalSalesByProductType(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("productType") String productType);

	@Query(value = """
			    SELECT
			        TO_CHAR(TO_DATE(sold_date, 'DD-MM-YYYY'), 'YYYY-MM') AS saleMonth,
			        LOWER(product_type) AS productType,
			        COALESCE(SUM(total), 0)
			    FROM non_fuel_sales
			    WHERE petrol_pump_id = :petrolPumpId
			    GROUP BY TO_CHAR(TO_DATE(sold_date, 'DD-MM-YYYY'), 'YYYY-MM'), LOWER(product_type)
			    ORDER BY saleMonth DESC
			""", nativeQuery = true)
	List<Object[]> getMonthWiseNonFuelSales(@Param("petrolPumpId") Integer petrolPumpId);

	@Query(value = """
			SELECT
			    TO_CHAR(s.created_time, 'YYYY-MM-DD') AS date,
			    s.product_type,
			    COALESCE(SUM(s.uom_qty), 0) AS total_quantity
			FROM non_fuel_sales s
			WHERE s.petrol_pump_id = :petrolPumpId
			GROUP BY TO_CHAR(s.created_time, 'YYYY-MM-DD'), s.product_type
			ORDER BY TO_CHAR(s.created_time, 'YYYY-MM-DD')
			""", nativeQuery = true)
	List<Object[]> getDailyNonFuelSales(@Param("petrolPumpId") Integer petrolPumpId);

	@Query(value = """
			    SELECT COALESCE(SUM(uom_qty), 0)
			    FROM non_fuel_sales
			    WHERE petrol_pump_id = :petrolPumpId
			      AND TO_TIMESTAMP(sold_date, 'DD-MM-YYYY HH24:MI') >= :sixMonthsAgo
			""", nativeQuery = true)
	Double getTotalNonFuelSalesQuantity(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("sixMonthsAgo") LocalDateTime sixMonthsAgo);

	@Query("SELECT nf.productType, SUM(nf.total), EXTRACT(MONTH FROM nf.createdTime) " + "FROM NonFuelSale nf "
			+ "WHERE nf.petrolPumpId = :petrolPumpId AND nf.createdTime >= :startDate "
			+ "GROUP BY nf.productType, EXTRACT(MONTH FROM nf.createdTime)")
	List<Object[]> fetchNonFuelSalesSummary(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("startDate") LocalDateTime startDate);

	@Query("SELECT n FROM NonFuelSale n WHERE n.petrolPumpId = :petrolPumpId AND FUNCTION('TO_DATE', n.soldDate, 'DD-MM-YYYY') IN :dates")
	List<NonFuelSale> findNonFuelSalesByPumpAndDates(@Param("petrolPumpId") Integer petrolPumpId,
			@Param("dates") List<LocalDate> dates);

	List<NonFuelSale> findByPetrolPumpId(Integer petrolPumpId);
}
