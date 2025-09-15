package com.efuel.repository;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.model.PurchaseDetails;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface PurchaseRepository extends JpaRepository<PurchaseDetails,Integer> {

    boolean existsByInvoiceNo(String invoiceNo);

    List<PurchaseDetails> findByIdAndPurchaseRequestType(Integer purchaseId, String purchaseReqType);

    @Query("SELECT p FROM PurchaseDetails p WHERE p.createdTime BETWEEN :startDateTime AND :endDateTime")
    List<PurchaseDetails> getRecordsByCreatedDate(@Param("startDateTime") LocalDateTime startDateTime,
                                                  @Param("endDateTime") LocalDateTime endDateTime);

    @Query("SELECT p FROM PurchaseDetails p JOIN FETCH p.petrolPump pp WHERE pp.id = :pumpId AND p.invoiceDate BETWEEN :start AND :end")
    List<PurchaseDetails> findByPumpAndDateRange(
            @Param("pumpId") Integer pumpId,
            @Param("start") String start,
            @Param("end") String end
    );


    @Query("SELECT p FROM PurchaseDetails p "
            + "LEFT JOIN FETCH p.fuelDetails "
            + "LEFT JOIN FETCH p.productDetails "
            + "WHERE p.id = :purchaseId AND p.purchaseRequestType = :purchaseReqType")
    List<PurchaseDetails> findByIdAndPurchaseRequestTypeWithDetails(
            @Param("purchaseId") Integer purchaseId,
            @Param("purchaseReqType") String purchaseReqType);


    @Query(value = "SELECT SUM(pp.uom_quantity) " +
            "FROM purchase_product pp " +
            "JOIN purchase_details pd ON pp.purchase_id = pd.id " +
            "JOIN petrol_pump p ON pd.petrol_pump_id = p.id " +
            "WHERE p.id = :petrolPumpId " +
            "AND pp.created_time >= :sixMonthsAgo", nativeQuery = true)
    Double getLastSixMonthsNonFuelPurchaseQuantity(@Param("petrolPumpId") Integer petrolPumpId,
                                                   @Param("sixMonthsAgo") LocalDateTime sixMonthsAgo);



    @Query("SELECT pd FROM PurchaseDetails pd " +
            "LEFT JOIN FETCH pd.fuelDetails fd " +
            "WHERE pd.petrolPump.id = :pumpId " +
            "AND pd.createdTime BETWEEN :startDate AND :endDate")
    List<PurchaseDetails> findAllByPumpIdAndDateRange(@Param("pumpId") Integer pumpId,
                                                      @Param("startDate") LocalDateTime startDate,
                                                      @Param("endDate") LocalDateTime endDate);



    @Query("SELECT pd FROM PurchaseDetails pd " +
            "LEFT JOIN FETCH pd.productDetails pp " +
            "WHERE pd.petrolPump.id = :pumpId " +
            "AND pd.createdTime BETWEEN :startDate AND :endDate")
    List<PurchaseDetails> findAllLubPurchaseByPumpIdAndDateRange(@Param("pumpId") Integer pumpId,
                                                      @Param("startDate") LocalDateTime startDate,
                                                      @Param("endDate") LocalDateTime endDate);

    @Query(value = """
    SELECT 
        TO_CHAR(pd.created_time, 'YYYY-MM') AS purchaseMonth,
        LOWER(pp.product_category) AS productCategory,
        SUM(CAST(pp.uom_quantity AS DOUBLE PRECISION)) AS totalPurchasedQuantity
    FROM purchase_details pd
    JOIN purchase_product pp ON pp.purchase_id = pd.id
    WHERE pd.petrol_pump_id = :petrolPumpId
      AND LOWER(COALESCE(pd.purchase_request_type, '')) = LOWER(:purchaseType)
    GROUP BY TO_CHAR(pd.created_time, 'YYYY-MM'), LOWER(pp.product_category)
    ORDER BY purchaseMonth DESC, productCategory
    """, nativeQuery = true)
    List<Object[]> getMonthWisePurchase(@Param("petrolPumpId") Integer petrolPumpId,
                                        @Param("purchaseType") String purchaseType);

    @Query(value = """
    SELECT 
        TO_CHAR(pd.created_time, 'YYYY-MM') AS purchaseMonth,
        LOWER(pft.fuel_type) AS fuelType,
        SUM(CAST(pft.litres AS DOUBLE PRECISION)) AS totalLitres
    FROM purchase_details pd
    JOIN purchase_fuel_type pft ON pft.purchase_id = pd.id
    WHERE pd.petrol_pump_id = :petrolPumpId
    GROUP BY TO_CHAR(pd.created_time, 'YYYY-MM'), LOWER(pft.fuel_type)
    ORDER BY purchaseMonth DESC, fuelType
    """, nativeQuery = true)
    List<Object[]> getMonthWiseFuelPurchase(@Param("petrolPumpId") Integer petrolPumpId);




    @Query("SELECT DISTINCT p FROM PurchaseDetails p " +
            "LEFT JOIN FETCH p.fuelDetails fd " +
            "LEFT JOIN FETCH p.productDetails pd " +
            "WHERE p.petrolPump.id = :petrolPumpId AND p.purchaseRequestType = :type")
    List<PurchaseDetails> findAllByPetrolPumpIdAndType(@Param("petrolPumpId") Integer petrolPumpId, @Param("type") String type);


    @Query("""
    SELECT SUM(pft.litres) FROM PurchaseFuelType pft
    WHERE pft.purchaseDetails.petrolPump.id = :petrolPumpId
      AND pft.purchaseDetails.purchaseRequestType = 'Fuel'
      AND pft.purchaseDetails.createdTime >= :startDate
""")
    Double getTotalFuelPurchaseLitresInLastSixMonths(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("startDate") LocalDateTime startDate
    );


    @Query(value = """
    SELECT 
        TO_CHAR(pp.created_time, 'YYYY-MM-DD') AS date,
        pp.product_type,
        COALESCE(SUM(pp.uom_quantity), 0) AS total_quantity
    FROM purchase_product pp
    JOIN purchase_details pd ON pp.purchase_id = pd.id
    WHERE pd.petrol_pump_id = :petrolPumpId
    GROUP BY TO_CHAR(pp.created_time, 'YYYY-MM-DD'), pp.product_type
    ORDER BY TO_CHAR(pp.created_time, 'YYYY-MM-DD')
    """, nativeQuery = true)
    List<Object[]> getDailyNonFuelPurchases(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("SELECT p FROM PurchaseDetails p WHERE p.petrolPump.id = :petrolPumpId")
    List<PurchaseDetails> getPurchasesByPetrolPump(@Param("petrolPumpId") Integer petrolPumpId);

    @EntityGraph(attributePaths = "fuelDetails")
    @Query("SELECT p FROM PurchaseDetails p WHERE p.petrolPump.id = :petrolPumpId AND p.purchaseRequestType = :type")
    List<PurchaseDetails> findAllByPetrolPumpIdAndTypeWithFuel(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("type") String type
    );


    // New
    @Query("SELECT p FROM PurchaseDetails p WHERE p.createdTime BETWEEN :start AND :end AND p.petrolPump.id = :petrolPumpId")
    List<PurchaseDetails> getRecordsByCreatedDateAndPetrolPumpId(@Param("start") LocalDateTime start,
                                                                 @Param("end") LocalDateTime end,
                                                                 @Param("petrolPumpId") Integer petrolPumpId);

    List<PurchaseDetails> findByPetrolPumpId(Integer petrolPumpId);
}
