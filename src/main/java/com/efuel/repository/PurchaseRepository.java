package com.efuel.repository;

import com.efuel.model.PurchaseDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface PurchaseRepository extends JpaRepository<PurchaseDetails,Integer> {

    boolean existsByInvoiceNo(String invoiceNo);

    List<PurchaseDetails> findByIdAndPurchaseRequestType(Integer purchaseId, String purchaseReqType);

    @Query("SELECT p FROM PurchaseDetails p WHERE p.createdTime BETWEEN :startDateTime AND :endDateTime")
    List<PurchaseDetails> getRecordsByCreatedDate(@Param("startDateTime") LocalDateTime startDateTime,
                                                  @Param("endDateTime") LocalDateTime endDateTime);


}
