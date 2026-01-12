package com.efuel.service;

import java.util.List;
import java.util.Map;

import com.efuel.input.ClosingVolumeInput;
import com.efuel.input.SalesCalculationInput;
import com.efuel.response.*;
import org.springframework.stereotype.Service;

@Service
public interface SaleCalculationService {
	public Map<String, List<Map<String, Object>>> getLastSixMonthsSalesReport(Integer petrolpumpId);

	public List<String> getAllThedespenseryUnit(Integer petrolpumpId);

	public List<SalesCalculationNozzleResponse> getAllNozzleDetailsOfADispensingUnit(String dispensingumit,
			Integer petrolPumpId, String date);

	public List<ProductCategoryDTO> getGroupedNonFuelSalesByDate(String date);

    SalesExpensesResponse getExpenseSummary(Integer petrolPumpId, String date);

	String saveSalesCalculation(Integer petrolPumpId,Integer userId, SalesCalculationInput salesCalculationInput) throws Exception;

	String storeStockData(Integer petrolPumpId,List<ClosingVolumeInput> closingVolumeInputs, String date);

	SalesDispensingUnitResponse getFuelSaleDetails(Integer petrolPumpId, String date);

	List<SalesPaymentResponse> getPaymentDetails(Integer petrolPumpId, String date);

    SummaryReportResponse getSummaryReport(Integer petrolPumpId, String date);

	String editSalesCalculation(Integer petrolPumpId, Integer userId, Integer salesCalculationId, SalesCalculationInput salesCalculationInput) throws Exception;

	String editStockData(Integer petrolPumpId, List<ClosingVolumeInput> closingVolumeInputs, String date);

	void deleteSalesCalculation(Integer petrolPumpId, Integer salesCalculationId, String storedDate);

	void approveSalesCalcualtion(Integer salesCalculationId, Integer petrolPumpId, Boolean isApproved, String remarks,Integer approvedById);

	List<SalesCalculationResponse> getSalesCalculationsByPetrolPumpId(Integer petrolPumpId);

	Map<String, Object> getAllFuelTypeAndTank(Integer petrolPumpId, String fuelType);

	List<FuelTypeGroupedResponse> getFuelTyoeAndTankNumbersByPetrolPumpId(Integer petrolPumpId);

}
