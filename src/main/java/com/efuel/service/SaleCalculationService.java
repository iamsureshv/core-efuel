package com.efuel.service;

import java.util.List;
import java.util.Map;

import com.efuel.input.DipInput;
import com.efuel.input.SalesCalculationInput;
import com.efuel.response.SalesExpensesResponse;
import org.springframework.stereotype.Service;

import com.efuel.response.ProductCategoryDTO;
import com.efuel.response.SalesCalculationNozzleResponse;

@Service
public interface SaleCalculationService {
	public Map<String, List<Map<String, String>>> getLastSixMonthsSalesReport(Integer petrolpumpId);

	public List<String> getAllThedespenseryUnit(Integer petrolpumpId);

	public List<SalesCalculationNozzleResponse> getAllNozzleDetailsOfADispensingUnit(String dispensingumit,
			Integer petrolPumpId, String date);

	public List<ProductCategoryDTO> getGroupedNonFuelSalesByDate(String date);

    SalesExpensesResponse getExpenseSummary(Integer petrolPumpId);

	String saveSalesCalculation(Integer petrolPumpId,Integer userId, SalesCalculationInput salesCalculationInput);

	String storeDipData(Integer petrolPumpId,List<DipInput> dipRequest);
}
