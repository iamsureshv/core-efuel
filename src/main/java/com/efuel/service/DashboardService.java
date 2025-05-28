package com.efuel.service;

import com.efuel.response.CreditAndPaymentResponse;
import com.efuel.response.SaleAndPurchaseResponse;
import org.springframework.stereotype.Service;

import java.util.Map;

@Service
public interface DashboardService  {
    SaleAndPurchaseResponse getSalesAndPurchaseDashboard(Integer petrolPumpId, String type,String fuelType);

    CreditAndPaymentResponse getCreditAndPayment(Integer petrolPumpId, String action);

    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId);
}
