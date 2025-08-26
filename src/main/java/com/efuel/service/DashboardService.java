package com.efuel.service;

import com.efuel.response.CreditAndPaymentResponse;
import com.efuel.response.FuelSalesAndPurchaseResponse;
import com.efuel.response.NonFuelSalesAndPurchaseResponse;
import org.springframework.stereotype.Service;

import java.util.Map;

@Service
public interface DashboardService  {

    CreditAndPaymentResponse getCreditAndPayment(Integer petrolPumpId, String month);


    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId, String year, String month);
  
    FuelSalesAndPurchaseResponse getFuelSalesAndPurchase(Integer petrolPumpId, String fuelType, String month,String year);

    NonFuelSalesAndPurchaseResponse getNonFuelSalesAndPurchase(Integer petrolPumpId, String productType, String month,String year );
}
