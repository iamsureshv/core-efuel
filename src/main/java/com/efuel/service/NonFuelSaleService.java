package com.efuel.service;


import com.efuel.input.NonFuelSaleInput;
import com.efuel.response.CategoryWiseNonFuelSaleResponse;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public interface NonFuelSaleService {

    String createNonFuelSale(List<NonFuelSaleInput> noneFuelSaleInput);

    List<CategoryWiseNonFuelSaleResponse> getCategoryWiseSales(Integer userId, Integer petrolPumpId, String soldDate);

   Map<String, Object> getMonthYearWithDates(Integer userId);

   Map<String, Object> editQuantity(List<NonFuelSaleInput> nonFuelSaleInputs);

   Map<String, Object> getCategoryWiseNonFuelSaleForSale(Integer petrolPumpId, String soldDate);

   Map<String, Object> getLastMonthsWiseNonFuelSalesSummary(Integer petrolPumpId);
}


