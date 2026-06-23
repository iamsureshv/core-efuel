package com.efuel.service;

import com.efuel.exceptions.EfuelException;
import com.efuel.input.*;
import com.efuel.model.Customer;
import com.efuel.model.NonFuelProducts;
import com.efuel.model.ProductsDetails;
import com.efuel.response.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.text.ParseException;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.List;
import java.util.Map;

public interface CreditService {

	String initiateCreditForFuel(List<FuelTypeCreditInput> requests);

	String initiateCreditForNonFuel(List<NonFuelTypeInput> request);

	CreditApprovalResponse approveCredit(Integer customerId, List<CreditApproveInput> approvals, String remarks,
			boolean approve, Integer approverId) throws ParseException;

	List<Map<String, Object>> getCreditDetailsByUserOrCustomer(Integer userId, Integer customerId, String creditReqType,
			LocalDateTime createdDate, Integer creditId, Integer petrolPumpId);

	List<CustomerResponse> getAllCustomers(Integer petrolPumpId);

	List<CustomerResponse> searchCustomersByNameOrCompanyName(String name);

	Customer addCustomerAndVehicles(Integer userId, CustomerVehicleInput request) throws Exception;

	List<ApprovedMonthResponse> getApprovedRequests(Integer petrolPumpId);

	String completeCreditRequests(Integer customerId, List<CreditCompleteInput> inputList,
			List<MultipartFile> driverPhoto, List<MultipartFile> receiptPhoto, String remarks)
			throws IOException, Exception;

	List<CreditCompletedDetailResponse> fetchApprovedFuelCreditDetails(Integer customerId, List<Integer> creditIds)
			throws Exception;

	List<CreditCompleteResponseNonFuel> fetchApprovedNonFuelCreditDetails(Integer customerId, List<Integer> creditIds)
			throws Exception;

	List<CustomerResponse> searchCustomersByFilters(String creditReqType, String month, String status,
			Integer petrolPumpId);

	void deleteCreditsByCustomerAndIds(Integer customerId, List<CreditApproveInput> creditInputs);

	void updateCreditsByCustomer(Integer customerId, List<FuelTypeCreditInput> creditUpdateInputs);

	void updateCreditsByCustomerForNonFuel(Integer customerId, List<NonFuelTypeInput> creditUpdateInputs);

	void createAdvanceSalary(AdvanceSalaryInput advanceSalaryInput);

	List<Map<String, Object>> getCreditDetails(Integer customerId, String creditReqType, Integer creditId,
			Integer petrolPumpId, String status, YearMonth month);

	List<Map<String, Object>> getCreditsAndAdvanceSalary(Integer petrolPumpId);

	List<Map<String, Object>> getAdvanceSalary(Integer requestId);

	Map<String, Object> updateAdvanceSalaryStatus(Integer requestId, Boolean isApproved, Double approvedAmount,
			String remarks, Integer approverUserId);

	void deleteAdvanceSalary(Integer advanceSalaryId);

	Map<String, Object> updateAdvanceSalary(Integer advanceSalaryId, AdvanceSalaryInput input);

	String getRejectedRemarkByCreditIds(List<Integer> creditIds, Integer customerId);

	List<AdvanceSalaryResponse> getAdvanceSalaryList(Integer userId, Integer petrolPumpId);

	String getRejectedRemarksByAdvanceSalaryId(Integer advanceSalaryId);

	List<Map<String, Object>> getAllFuelDetails(Integer petrolPumpId);

	List<Map<String, Object>> getAllProductDetails(Integer petrolPumpId);

	Map<String, String> getProductsByCategory(String category, Integer petrolPumpId);

	List<Map<String, Object>> getCreditDetailsAfterApproveByUserOrCustomer(Integer userId, Integer customerId,
			String creditReqType, String approvedDate);

	Map<String, Object> getCreditForSaleCalculation(String date, Integer petrolPumpId);

	Map<String, Object> editCreditCustomer(String customerData, MultipartFile identityProof, MultipartFile bankCheque);

	Map<String, Object> getGivenCredit(Integer customerId);

	byte[] generateFuelAndNonFuelCreditExcel(Integer petrolPumpId, String startDate, String endDate);

	List<AdvanceSalaryResponse> getApprovedAdvanceSalaryList(Integer userId, Integer petrolPumpId);

	String uploadBulkCreditExcel(MultipartFile file, Integer petrolPumpId) throws EfuelException;

	void addProducts(ProductsDetails productsDetails);

	void addNonFuelProducts(NonFuelProducts nonFuelProducts);
}
