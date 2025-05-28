package com.efuel.service;

import com.efuel.response.CreditAndPaymentResponse;
import com.efuel.response.FuelSalesAndPurchaseResponse;
import com.efuel.response.NonFuelSalesAndPurchaseResponse;
import org.springframework.stereotype.Service;

import java.util.Map;

@Service
public interface DashboardService  {

    CreditAndPaymentResponse getCreditAndPayment(Integer petrolPumpId, String action);


    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId);
  
    FuelSalesAndPurchaseResponse getFuelSalesAndPurchase(Integer petrolPumpId, String fuelType, String month);

    NonFuelSalesAndPurchaseResponse getNonFuelSalesAndPurchase(Integer petrolPumpId, String productType, String month);
}
