package com.efuel.service;

import com.efuel.input.FuelPurchaseInput;
import com.efuel.input.NonFuelPurchaseInput;
import com.efuel.model.PurchaseDetails;
import com.efuel.response.MonthlyPurchaseResponse;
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

    String excelUploadPurchase(MultipartFile file, Integer petrolPumpId) throws IOException;

//    ResponseEntity<byte[]> fetchFile(String fileName);

//    public Resource fetchImage(String folderName, String fileName);

}
