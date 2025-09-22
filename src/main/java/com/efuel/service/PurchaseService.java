package com.efuel.service;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.input.FuelPurchaseInput;
import com.efuel.input.NonFuelPurchaseInput;
import com.efuel.model.PurchaseDetails;
import com.efuel.response.MonthlyPurchaseResponse;
import org.springframework.core.io.Resource;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public interface PurchaseService {
    String saveFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf);

    String saveNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf);

    List<MonthlyPurchaseResponse> getMonthlyPurchases(Integer petrolPumpId);

    List<Map<String, Object>> getFuelPurchaseDetailsByPurchaseIdAndType(Integer purchaseId, String upperCase) throws Exception;

    String updateFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf) throws Exception;

    String updateNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf) throws Exception;

    byte[] generateExcel(List<PurchaseDetails> purchases) throws IOException;

    List<PurchaseDetails> getPurchasesBetweenDatesAndPump(LocalDate startDate, LocalDate endDate, Integer petrolPumpId);

//    ResponseEntity<byte[]> fetchFile(String fileName);

//    public Resource fetchImage(String folderName, String fileName);
}
