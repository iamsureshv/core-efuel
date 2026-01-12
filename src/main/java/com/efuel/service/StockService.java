package com.efuel.service;

import com.efuel.input.DailySalesInput;
import com.efuel.input.FuelStockInput;
import com.efuel.input.NonFuelStockInput;
import com.efuel.model.FuelStock;
import com.efuel.model.NonFuelStock;
import com.efuel.model.Sale;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public interface StockService {

    Map<String, Object> getFuelStock(Integer petrolPumpId);

    Map<String, Object> getAllNonFuelStock(Integer petrolPumpId);

    Map<String, Object> createFuelStock(FuelStockInput fuelStockInput);

    Map<String, Object> updateFuelStock(FuelStockInput fuelStockInput);

//    Map<String, Object> inactiveFuelStock(FuelStockInput fuelStockInput);

    Map<String, Object> createNonFuelStock(NonFuelStockInput nonFuelStockInput);

    Map<String, Object> updateNonFuelStock(NonFuelStockInput nonFuelStockInput);

//    Map<String, Object> inactiveNonFuelStock(NonFuelStockInput NonFuelStockInput);

    Map<String, Object> inActiveStock(Integer id, String stockType);

    Map<String, Object> getFuelStockLogByDate(Integer petrolPumpId, String yesterdayDate, String fuelType);

    Map<String, Object> getTankAndFuelStockLogByDate(Integer petrolPumpId, String yesterdayDate, String fuelType);

    Map<String, Object> meeterReading(Integer petrolPumpId, String fuelType, String date);

    String saveDailySalesData(List<DailySalesInput> salesInput) throws Exception;

    String uploadLastSixMonthsDailySalesExcel(MultipartFile file) throws Exception;

    String updateDailySalesData(List<DailySalesInput> salesInput,Integer petrolPumpId) throws Exception;

    ResponseEntity<?> getDailySalesRegiterDeails(String saleDate, Integer petrolPumpId);

    List<Sale> getSalesBetweenDates(LocalDate startDate, LocalDate endDate,Integer petrolPumpId);

//    byte[] generateExcel(List<Sale> purchases) throws IOException;

    Map<String, Object> getMonthlyGroupedFuelStockLogs(Integer petrolPumpId);

    Map<String, Object> getGroupedFuelStockLogResponse(Integer petrolPumpId, String date);

    List<NonFuelStock> getExpiringStocksInNext10Days();

    List<FuelStock> getAllLowFuelStock();

    byte[] generateDSRExcel(List<Sale> sales,Integer petrolPumpId) throws IOException;

    byte[] generateSalesCalculationExcel(List<LocalDate> dates, Integer petrolPumpId) throws IOException;

    ByteArrayInputStream generateFuelStockLogExcel(Integer petrolPumpId, String fromDate, String toDate) throws IOException;

    public Map<String, Object> getAllFuelDetails(Integer petrolPumpId, String date);
}
