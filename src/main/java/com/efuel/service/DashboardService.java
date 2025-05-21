package com.efuel.service;

import com.efuel.response.SaleAndPurchaseResponse;
import org.springframework.stereotype.Service;

@Service
public interface DashboardService  {
    SaleAndPurchaseResponse getSalesAndPurchaseDashboard(Integer petrolPumpId, String type,String fuelType);
}
