package com.efuel.repository;

import com.efuel.model.CreditDetails;
import com.efuel.model.CreditRequestType;
import com.efuel.model.User;
import com.efuel.response.ApprovedResponse;
import com.efuel.response.CreditGivenResponse;
import com.efuel.response.FuelCreditResponse;
import com.efuel.response.NonFuelCreditResponse;
import com.google.api.gax.rpc.ServerStream;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;
import java.util.Optional;

@Repository
public interface CreditRepository extends JpaRepository<CreditDetails,Integer> {

    List<CreditDetails> findByCustomerId(Integer customerId);

    List<CreditDetails> findByUserId(Integer userId);

    @Query("SELECT DISTINCT c FROM CreditDetails c WHERE c.status = 'Approved'")
    List<CreditDetails> findByStatus(String approved);

    List<CreditDetails> findByCustomerIdAndCreditRequestType(Integer customerId, CreditRequestType creditRequestType);

    @Query("SELECT cd FROM CreditDetails cd WHERE cd.customer.id = :customerId AND cd.creditRequestType = :creditRequestType AND cd.status = 'approved'")
    List<CreditDetails> findByCustomerIdAndCreditRequestTypeAndStatus(@Param("customerId") Integer customerId, @Param("creditRequestType") CreditRequestType creditRequestType);

    @Query("SELECT c FROM CreditDetails c WHERE c.customer.id = :customerId AND c.creditRequestType = :creditRequestType")
    List<CreditDetails> findByCustomerIdAndCreditRequestTypes(@Param("customerId") Integer customerId, @Param("creditRequestType") CreditRequestType creditRequestType);

    @Query("SELECT c FROM CreditDetails c WHERE c.customer.id = :customerId AND c.creditRequestType = :creditReqType AND c.status = 'Pending'")
    List<CreditDetails> findPendingCreditsByCustomerIdAndType(@Param("customerId") Integer customerId, @Param("creditReqType") CreditRequestType creditReqType);

    List<CreditDetails> findByUserIdAndCreditRequestType(Integer userId, CreditRequestType creditRequestType);

    List<CreditDetails> findByCustomerIdAndCreatedDate(Integer customerId, LocalDateTime date);

    @Query("SELECT c FROM CreditDetails c WHERE c.customer.id = :customerId AND c.createdDate BETWEEN :startDate AND :endDate")
    List<CreditDetails> findByCustomerIdAndCreatedDateRange(

            @Param("customerId") Integer customerId,
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate);

    Optional<CreditDetails> findByCreatedBy(String createdBy);


    Optional<CreditDetails> findByCreatedByAndUserId(String createdBy, Integer userId);

    Optional<CreditDetails> findTopByCreatedByOrderByCreatedDateDesc(String fullName);

    List<CreditDetails> findByCustomerIdAndCreditRequestTypeOrderByCreatedDateDesc(Integer customerId, CreditRequestType creditRequestType);

    @Query("SELECT cd FROM CreditDetails cd WHERE cd.customer.id = :customerId ORDER BY cd.createdDate DESC")
    List<CreditDetails> findByCustomerIdOrderByCreatedDateDesc(Integer customerId);

    @Query("SELECT cd FROM CreditDetails cd WHERE cd.customer.id = :customerId AND (:creditReqType IS NULL OR cd.creditRequestType = :creditReqType) AND (:createdDateTime IS NULL OR cd.createdDate BETWEEN :createdDateTimeStart AND :createdDateTimeEnd)")
    List<CreditDetails> findByCustomerIdAndFilters(
            @Param("customerId") Integer customerId,
            @Param("creditReqType") CreditRequestType creditReqType,
            @Param("createdDateTimeStart") LocalDateTime createdDateTimeStart,
            @Param("createdDateTimeEnd") LocalDateTime createdDateTimeEnd);

    @Query("SELECT c FROM CreditDetails c WHERE c.petrolPumpId = :petrolPumpId ORDER BY c.createdDate DESC")
    List<CreditDetails> findAllOrderByCreatedDateDesc(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("SELECT c FROM CreditDetails c WHERE c.petrolPumpId = :petrolPumpId AND LOWER(c.status) = 'pending' ORDER BY c.createdDate DESC")
    List<CreditDetails> findAllCreditDetailsOrderByCreatedDateDescANDStatusPending(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("SELECT c FROM CreditDetails c WHERE c.createdDate = :createdDate AND (c.customer.id = :customerId OR :customerId IS NULL) AND c.status = 'Rejected'")
    List<CreditDetails> findAllRejectedByDateAndCustomerId(
            @Param("createdDate") Date createdDate,
            @Param("customerId") Integer customerId
    );

    List<CreditDetails> findPendingCreditsByCustomerId(Integer customerId);

    Optional<CreditDetails> findByIdAndCustomer_IdAndPetrolPumpId(Integer id, Integer customerId, Integer petrolPumpId);

    Optional<CreditDetails> findByIdAndCustomerId(Integer creditId, Integer customerId);
    List<CreditDetails> findByIdInAndCustomerId(List<Integer> creditIds, Integer customerId);

//    @Query("SELECT new com.efuel.response.CreditGivenResponse(c.id, c.name, SUM(ca.totalCreditGivenAmount)) " +
//            "FROM CreditAmount ca " +
//            "JOIN ca.customer c " +
//            "WHERE ca.petrolPumpId = :petrolPumpId " +
//            "AND FUNCTION('TO_CHAR', ca.updatedDate, 'YYYY-MM-DD') = :completedDate " +
//            "AND ca.status = 'Approved' " +
//            "GROUP BY c.id, c.name")
//    List<CreditGivenResponse> findCreditGivenByPumpAndDate(@Param("petrolPumpId") Integer petrolPumpId,
//                                                           @Param("completedDate") String completedDate);

    @Query("SELECT new com.efuel.response.CreditGivenResponse(c.id, c.name, SUM(ca.totalCreditGivenAmount)) " +
            "FROM CreditAmount ca " +
            "JOIN ca.customer c " +
            "WHERE ca.petrolPumpId = :petrolPumpId " +
            "AND ca.creditDate = :completedDate " +
            "AND ca.status = 'Approved' " +
            "GROUP BY c.id, c.name")
    List<CreditGivenResponse> findCreditGivenByPumpAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                                           @Param("completedDate") String completedDate);


//    @Query("SELECT new com.efuel.response.FuelCreditResponse(" +
//            "v.fuelType, " +  // No .name() needed here
//            "v.approvedLitres, " +
//            "cd.creditAmount) " +
//            "FROM CreditDetails cd " +
//            "JOIN cd.vehicleDetails v " +
//            "JOIN cd.customer c " +
//            "WHERE c.id = :customerId " +
//            "AND cd.petrolPumpId = :petrolPumpId " +
//            "AND cd.status = 'Completed' " +
//            "AND FUNCTION('TO_CHAR', cd.completedDate, 'YYYY-MM-DD') = :completedDate")
//    List<FuelCreditResponse> getFuelCreditDetails(@Param("customerId") Integer customerId,
//                                                  @Param("petrolPumpId") Integer petrolPumpId,
//                                                  @Param("completedDate") String completedDate);


    @Query("SELECT new com.efuel.response.FuelCreditResponse(" +
            "v.fuelType, " +
            "SUM(v.approvedLitres), " +
            "SUM(cd.creditAmount)) " +
            "FROM CreditDetails cd " +
            "JOIN cd.vehicleDetails v " +
            "JOIN cd.customer c " +
            "WHERE c.id = :customerId " +
            "AND cd.petrolPumpId = :petrolPumpId " +
            "AND cd.status = 'Completed' " +
            "AND FUNCTION('TO_CHAR', cd.completedDate, 'YYYY-MM-DD') = :completedDate " +
            "GROUP BY v.fuelType")
    List<FuelCreditResponse> getFuelCreditDetails(@Param("customerId") Integer customerId,
                                                  @Param("petrolPumpId") Integer petrolPumpId,
                                                  @Param("completedDate") String completedDate);

//    @Query("SELECT new com.efuel.response.NonFuelCreditResponse( " +
//            "pd.productName, pd.approvedQuantity, cd.creditAmount) " +
//            "FROM CreditDetails cd " +
//            "left JOIN cd.productDetails pd " +
//            "left JOIN cd.customer c " +
//            "WHERE c.id = :customerId " +
//            "AND cd.petrolPumpId = :petrolPumpId " +
//            "AND cd.status = 'Completed' " +
//            "AND FUNCTION('TO_CHAR', cd.completedDate, 'YYYY-MM-DD') = :completedDate"
//           )
//    List<NonFuelCreditResponse> getNonFuelCreditDetails(@Param("customerId") Integer customerId,
//                                                        @Param("petrolPumpId") Integer petrolPumpId,
//                                                        @Param("completedDate") String completedDate);

    @Query("SELECT new com.efuel.response.NonFuelCreditResponse( " +
            "pd.productName, " +
            "SUM(pd.approvedQuantity), " +
            "SUM(cd.creditAmount)) " +
            "FROM CreditDetails cd " +
            "JOIN cd.productDetails pd " +
            "LEFT JOIN cd.customer c " +
            "WHERE c.id = :customerId " +
            "AND cd.petrolPumpId = :petrolPumpId " +
            "AND cd.status = 'Completed' " +
            "AND FUNCTION('TO_CHAR', cd.completedDate, 'YYYY-MM-DD') = :completedDate " +
            "GROUP BY pd.productName")
    List<NonFuelCreditResponse> getNonFuelCreditDetails(@Param("customerId") Integer customerId,
                                                        @Param("petrolPumpId") Integer petrolPumpId,
                                                        @Param("completedDate") String completedDate);



    @Query(value = "SELECT SUM(credit_given_amount) FROM credit_amount WHERE petrol_pump_id = :petrolPumpId AND DATE(created_date) = :date", nativeQuery = true)
    Double findTotalCreditGivenAmountByPetrolPumpIdAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                                           @Param("date") LocalDate date);

//    @Query("SELECT new com.efuel.response.CreditGivenResponse(c.id, c.name, SUM(ca.totalCreditGivenAmount)) " +
//            "FROM CreditAmount ca " +
//            "JOIN ca.customer c " +
//            "WHERE ca.petrolPumpId = :petrolPumpId " +
//            "AND FUNCTION('DATE_TRUNC', 'day', ca.completedDate) = FUNCTION('TO_DATE', :completedDate, 'DD-MM-YYYY') " +
//            "AND ca.status = 'Completed' " +
//            "GROUP BY c.id, c.name")
//    List<CreditGivenResponse> findSaleCreditGivenByPumpAndDate(@Param("petrolPumpId") Integer petrolPumpId,
//                                                           @Param("completedDate") String completedDate);


    @Query("SELECT new com.efuel.response.CreditGivenResponse(c.id, c.name, SUM(cd.creditAmount)) " +
            "FROM CreditDetails cd " +
            "JOIN cd.customer c " +
            "WHERE cd.petrolPumpId = :petrolPumpId " +
            "AND FUNCTION('DATE_TRUNC', 'day', cd.completedDate) = FUNCTION('TO_DATE', :completedDate, 'DD-MM-YYYY') " +
            "AND cd.status = 'Completed' " +
            "GROUP BY c.id, c.name")
    List<CreditGivenResponse> findSaleCreditGivenByPumpAndDate(@Param("petrolPumpId") Integer petrolPumpId,
                                                               @Param("completedDate") String completedDate);



    @Query("SELECT c.completedDate, p.productType, SUM(p.givenQuantity) " +
            "FROM CreditDetails c " +
            "JOIN c.productDetails p " +
            "WHERE c.petrolPumpId = :petrolPumpId " +
            "AND c.creditRequestType = 'NON_FUEL' " +
            "AND c.completedDate IS NOT NULL " +
            "AND c.completedDate >= :startDate " +
            "GROUP BY c.completedDate, p.productType")
    List<Object[]> getDailyNonFuelCreditSales(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("startDate") LocalDateTime startDate);


    @Query("SELECT FUNCTION('TO_CHAR', c.completedDate, 'yyyy-MM'), p.productType, SUM(p.givenQuantity) " +
            "FROM CreditDetails c " +
            "JOIN c.productDetails p " +
            "WHERE c.petrolPumpId = :petrolPumpId " +
            "AND c.creditRequestType = 'NON_FUEL' " +
            "AND c.completedDate IS NOT NULL " +
            "GROUP BY FUNCTION('TO_CHAR', c.completedDate, 'yyyy-MM'), p.productType")
    List<Object[]> getMonthWiseNonFuelCreditSales(@Param("petrolPumpId") Integer petrolPumpId);


    @Query(value = """
    SELECT COALESCE(SUM(p.given_quantity), 0)
    FROM credits c
    JOIN products p ON c.products_id = p.id
    WHERE c.petrol_pump_id = :petrolPumpId
      AND c.credit_request_type = 'NON_FUEL'
      AND c.completed_date >= :sixMonthsAgo
""", nativeQuery = true)
    Double getTotalNonFuelCreditSalesQuantity(@Param("petrolPumpId") Integer petrolPumpId,
                                              @Param("sixMonthsAgo") LocalDateTime sixMonthsAgo);


    List<CreditDetails> findByPetrolPumpIdAndStatusAndCreatedDateBetween(
            Integer petrolPumpId, String status, LocalDateTime startDate, LocalDateTime endDate);

    @Query("SELECT CASE WHEN COUNT(c) > 0 THEN true ELSE false END " +
            "FROM CreditDetails c " +
            "WHERE c.petrolPumpId = :pumpId " +
            "AND c.assignedToUserId = :userId " +
            "AND UPPER(c.status) = 'APPROVED'")
    boolean existsApprovedRequest(@Param("pumpId") Integer pumpId, @Param("userId") Integer userId);


    @Query("""
   SELECT new com.efuel.response.ApprovedResponse(
       c.customer.name,
       c.customer.id,
       c.petrolPumpId,
       c.approvedBy,
       c.status,
       c.createdDate,
       c.approvedDate,
       c.creditRequestType
   )
   FROM CreditDetails c
   WHERE c.status = :status
     AND (:pumpId IS NULL OR c.petrolPumpId = :pumpId)
   ORDER BY c.approvedDate DESC
   """)
    List<ApprovedResponse> findApprovedResponses(@Param("status") String status,
                                                 @Param("pumpId") Integer pumpId);


    @Query("SELECT c FROM CreditDetails c WHERE c.id IN :creditIds")
    List<CreditDetails> findByIds(List<Integer> creditIds);

}