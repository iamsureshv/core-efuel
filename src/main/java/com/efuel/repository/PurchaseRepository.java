package com.efuel.repository;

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

    @Query("SELECT p FROM PurchaseDetails p WHERE p.petrolPump.id = :pumpId AND p.invoiceDate BETWEEN :start AND :end")
    List<PurchaseDetails> findByPumpAndDateRange(@Param("pumpId") Integer pumpId, @Param("start") LocalDate start, @Param("end") LocalDate end);

    @Query("SELECT p FROM PurchaseDetails p "
            + "LEFT JOIN FETCH p.fuelDetails "
            + "LEFT JOIN FETCH p.productDetails "
            + "WHERE p.id = :purchaseId AND p.purchaseRequestType = :purchaseReqType")
    List<PurchaseDetails> findByIdAndPurchaseRequestTypeWithDetails(
            @Param("purchaseId") Integer purchaseId,
            @Param("purchaseReqType") String purchaseReqType);
}
