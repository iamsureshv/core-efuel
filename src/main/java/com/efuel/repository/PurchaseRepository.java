package com.efuel.repository;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.model.PurchaseDetails;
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

    @Query(value = "SELECT SUM(invoice_amount) FROM purchase_details " +
            "WHERE petrol_pump_id = :petrolPumpId " +
            "AND EXTRACT(MONTH FROM created_time) = :month", nativeQuery = true)
    Double getTotalPurchase(@Param("petrolPumpId") Integer petrolPumpId,
                            @Param("month") Integer month);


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
    @Query("SELECT TO_CHAR(pd.createdTime, 'YYYY-MM') AS purchaseMonth, SUM(pd.invoiceAmount) " +
            "FROM PurchaseDetails pd " +
            "WHERE pd.petrolPump.id = :petrolPumpId AND pd.purchaseRequestType = :type " +
            "GROUP BY TO_CHAR(pd.createdTime, 'YYYY-MM') " +
            "ORDER BY purchaseMonth DESC")
    List<Object[]> getMonthWisePurchase(@Param("petrolPumpId") Integer petrolPumpId,
                                        @Param("type") String type);

    @Query("SELECT p FROM PurchaseDetails p WHERE p.petrolPump.id = :petrolPumpId AND p.purchaseRequestType = :type")
    List<PurchaseDetails> findAllByPetrolPumpIdAndType(@Param("petrolPumpId") Integer petrolPumpId, @Param("type") String type);
}
