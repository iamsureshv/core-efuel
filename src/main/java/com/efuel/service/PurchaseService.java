package com.efuel.service;

import com.efuel.input.FuelPurchaseInput;
import com.efuel.input.NonFuelPurchaseInput;
import com.efuel.response.MonthlyPurchaseResponse;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Service
public interface PurchaseService {
    String saveFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf);

    String saveNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf);

    List<MonthlyPurchaseResponse> getMonthlyPurchases();

    List<Map<String, Object>> getFuelPurchaseDetailsByPurchaseIdAndType(Integer purchaseId, String upperCase);

    String updateFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf) throws IOException;

    String updateNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf) throws IOException;
}
