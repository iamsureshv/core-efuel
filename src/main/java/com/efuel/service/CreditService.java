package com.efuel.service;


import com.efuel.input.*;
import com.efuel.model.Customer;
import com.efuel.response.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

public interface CreditService {

    String initiateCreditForFuel(List<FuelTypeCreditInput> request);

    String initiateCreditForNonFuel(List<NonFuelTypeInput> request);

    CreditApprovalResponse approveCredit(Integer customerId, List<CreditApproveInput> approvals, String remarks, boolean approve, Integer approverId);

    List<Map<String, Object>> getCreditDetailsByUserOrCustomer(Integer userId, Integer customerId, String creditReqType);


    List<CustomerResponse> getAllCustomers();

    List<CustomerResponse> searchCustomersByNameOrCompanyName(String name);

    Customer addCustomerAndVehicles(Integer userId ,CustomerVehicleInput request) throws Exception;

    List<ApprovedMonthResponse> getApprovedRequests();

    String completeCreditRequests(Integer customerId, List<CreditCompleteInput> inputList, MultipartFile driverPhoto, MultipartFile receiptPhoto) throws IOException, Exception;

    List<CreditCompletedDetailResponse> fetchApprovedFuelCreditDetails(Integer customerId) throws Exception;

    List<CreditCompleteResponseNonFuel> fetchApprovedNonFuelCreditDetails(Integer customerId) throws Exception;

   List< Map<String, Object>> getCreditDetailsAfterApproveByUserOrCustomer(Integer userId, Integer customerId, String creditReqType);

    void deleteCreditsByCustomerAndDate(Integer customerId, String createdDate);
}
