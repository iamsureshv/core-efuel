package com.efuel.service;

import com.efuel.input.DailySaleRegisterInput;
import com.efuel.input.SaleCalculationInput;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;
import java.util.Objects;

@Service
public interface SaleService {

    //todo
//    Map<String, Object> createSaleCalculation(String saleCalculationRequest, MultipartFile dispensingUnitReceipt) throws Exception;

    Map<String, Object> createDailySaleRegister(DailySaleRegisterInput dailySaleRegisterInput);

    Map<String, Object> getYesterDaySale(Integer petrolPumpId, String createdDate, String fuelType);

    Map<String, Object> getAllSaleMonthYearWithDates(Integer petrolPumpId);

    Map<String, Object> getAllSalesByDateAndFuelType(String date, String fuelType);

}
