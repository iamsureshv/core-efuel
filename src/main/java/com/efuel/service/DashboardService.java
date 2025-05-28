package com.efuel.service;

import com.efuel.response.CreditAndPaymentResponse;
import com.efuel.response.FuelSalesAndPurchaseResponse;
import com.efuel.response.NonFuelSalesAndPurchaseResponse;
import org.springframework.stereotype.Service;

@Service
public interface DashboardService  {

    CreditAndPaymentResponse getCreditAndPayment(Integer petrolPumpId, String action);

    FuelSalesAndPurchaseResponse getFuelSalesAndPurchase(Integer petrolPumpId, String fuelType, String month);

    NonFuelSalesAndPurchaseResponse getNonFuelSalesAndPurchase(Integer petrolPumpId, String productType, String month);
}
