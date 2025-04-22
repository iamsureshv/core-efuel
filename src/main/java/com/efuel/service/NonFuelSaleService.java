package com.efuel.service;


import com.efuel.input.NonFuelSaleInput;
import com.efuel.response.CategoryWiseNonFuelSaleResponse;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public interface NonFuelSaleService {

    String createNonFuelSale(List<NonFuelSaleInput> noneFuelSaleInput);

    List<CategoryWiseNonFuelSaleResponse> getCategoryWiseSales(Integer userId, String soldDate);

   Map<String, Object> getMonthYearWithDates(Integer userId);
}
