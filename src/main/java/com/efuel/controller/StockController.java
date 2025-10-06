package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.Sale;
import com.efuel.service.StockService;
import com.efuel.service.TankService;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

@RestController
@RequestMapping("/efuel/stock")
@RequiredArgsConstructor
public class StockController {

    private final StockService stockService;
    private final TankService tankService;

     /*
     * This api for get all fuel stock
     */
    @GetMapping("/getallstock")
    public ResponseEntity<?> getAllStock(@RequestParam Integer petrolPumpId){
        try {
            Map<String,Object> response = stockService.getFuelStock(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
     * This api for get all non-fuel stock
     */
    @GetMapping("/getallnonfuelstock")
    public ResponseEntity<?> getAllNonFuelStock(@RequestParam Integer petrolPumpId){
        try {
            Map<String,Object> response = stockService.getAllNonFuelStock(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     * This api for add fuel stock
     */
    @PostMapping("/addfuelstock")
    public ResponseEntity<?> addFuelStock(@RequestBody FuelStockInput fuelStockInput){
        try {
            Map<String, Object> response = stockService.createFuelStock(fuelStockInput);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
     * This api for update fuel stock
     */
    @PostMapping("/updatefuelstock")
    public ResponseEntity<?> updateFuelStock(@RequestBody FuelStockInput fuelStockInput){
        try {
            Map<String, Object> response = stockService.updateFuelStock(fuelStockInput);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     * This api for add non-fuel stock
     */
    @PostMapping("/addnonfuelstock")
    public ResponseEntity<?> addNonFuelStock(@RequestBody NonFuelStockInput nonFuelStockInput){
        try {
            Map<String, Object> response = stockService.createNonFuelStock(nonFuelStockInput);
            return ResponseEntity.ok(response);

        } catch (RuntimeException e){
            return ResponseEntity
                    .status(HttpStatus.BAD_REQUEST)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        }
    }


    /*
     * This api for update non-fuel stock
     */
    @PostMapping("/updatenonfuelstock")
    public ResponseEntity<?> updateNonFuelStock(@RequestBody NonFuelStockInput nonFuelStockInput){
        try {
            Map<String, Object> response = stockService.updateNonFuelStock(nonFuelStockInput);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     * This api for remove non-fuel stock
     */
    @DeleteMapping("/removestock")
    public ResponseEntity<?> removeNonFuelStock(@RequestParam Integer id, @RequestParam String stockType){
        try {
            Map<String, Object> response = stockService.inActiveStock(id,stockType);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
     * This api for get all fuel stock log for specific date
     */
    @GetMapping("/getallfuelstocklog")
    public ResponseEntity<?> getAllFuelStockLog(@RequestParam Integer petrolPumpId, @RequestParam String yesterDayDate, @RequestParam String fuelType){
        try {
            Map<String,Object> response = stockService.getFuelStockLogByDate(petrolPumpId, yesterDayDate,fuelType);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
     * This api for get all tank by fuel type and petrol pump id
     */
    @GetMapping("/getalltankbyfueltype")
    public ResponseEntity<?> getAllTankByFuelAndPetrolPumpId(@RequestParam Integer petrolPumpId, @RequestParam String fuelType){
        try {
            Map<String,Object> response = tankService.getAllTankByFuelType(petrolPumpId,fuelType);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    /*
     * This api for get all tank by fuel type and petrol pump id
     */
    @GetMapping("/getalltankandfuelstock")
    public ResponseEntity<?> getAllTankByFuelAndPetrolPumpId(@RequestParam Integer petrolPumpId, @RequestParam @DateTimeFormat(pattern = "dd-MM-yyyy") String yesterdayDate, @RequestParam String fuelType){
        try {
            Map<String,Object> response = stockService.getTankAndFuelStockLogByDate(petrolPumpId,yesterdayDate,fuelType);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    /*
     * This api for get all meeter reading
     */
    @GetMapping("/getallmeterreading")
    public ResponseEntity<?> meterReadingByFuelAndPetrolPumpId(@RequestParam Integer petrolPumpId, @RequestParam String fuelType, @RequestParam String date){
        try {
            Map<String,Object> response = stockService.meeterReading(petrolPumpId,fuelType, date);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @PostMapping(value = "/submitdsr", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> submitSalesReport(
            @RequestParam("petrolPumpId") Integer petrolPumpId,
            @RequestParam("userId") Integer userId,
            @RequestPart("dailySalesData") String dailySalesJson
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));

            List<DailySalesInput> salesInputs = objectMapper.readValue(
                    dailySalesJson,
                    new TypeReference<List<DailySalesInput>>() {}
            );

            for (DailySalesInput input : salesInputs) {
                input.setPetrolPumpId(petrolPumpId);
                input.setUserId(userId);
            }
            String message = stockService.saveDailySalesData(salesInputs);
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, message));

        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, "Something went wrong: " + e.getMessage()));
        }
    }


    @PostMapping("/uploadDailySalesLastSixMonths")
    public ResponseEntity<String> uploadDailySalesLastSixMonths(@RequestParam("file") MultipartFile file) throws Exception {
        String result = stockService.uploadLastSixMonthsDailySalesExcel(file);
        return ResponseEntity.ok(result);
    }


    @PutMapping(value = "/updatedsr", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> updateSalesReport(
            @RequestParam("petrolPumpId") Integer petrolPumpId,
            @RequestParam("date") @DateTimeFormat(pattern = "dd-MM-yyyy") String date,
            @RequestPart("dailySalesData") String dailySalesJson
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));

            List<DailySalesInput> salesInputList = objectMapper.readValue(dailySalesJson, new TypeReference<List<DailySalesInput>>() {});

            for (DailySalesInput salesInput : salesInputList) {
                salesInput.setDate(date);
            }

            String message = stockService.updateDailySalesData(salesInputList, petrolPumpId);

            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, message));

        } catch (Exception e) {
            System.err.println("Error updating sales report: " + e.getMessage());
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }


    @GetMapping("/getdsr")
    public  ResponseEntity<?> getDailySalesRegisterDetails(@RequestParam("saleDate") String saleDate,@RequestParam("petrolPumpId") Integer petrolPumpId ){
        return stockService.getDailySalesRegiterDeails(saleDate, petrolPumpId);
    }

    @GetMapping("/downloaddsr")
    public ResponseEntity<?> downloadDSRAndSalesCalculation(
            @RequestParam("startDate") String startDateStr,
            @RequestParam("endDate") String endDateStr,
            @RequestParam("petrolPumpId") Integer petrolPumpId
    ) throws IOException {

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        LocalDate startDate = LocalDate.parse(startDateStr.trim(), formatter);
        LocalDate endDate = LocalDate.parse(endDateStr.trim(), formatter);

        List<Sale> sales = stockService.getSalesBetweenDates(startDate, endDate, petrolPumpId);
        List<LocalDate> dateList = startDate.datesUntil(endDate.plusDays(1)).collect(Collectors.toList());

        // ✅ If no sales data and no date range → return message
        if ((sales == null || sales.isEmpty()) && (dateList == null || dateList.isEmpty())) {
            return ResponseEntity.badRequest()
                    .body(Collections.singletonMap("message", "No data found for the given date range."));
        }

        byte[] dsrBytes = null;
        byte[] salesCalcBytes = null;

        // ✅ Generate only if there is data
        if (sales != null && !sales.isEmpty()) {
            dsrBytes = stockService.generateDSRExcel(sales, petrolPumpId);
        }

        if (dateList != null && !dateList.isEmpty()) {
            salesCalcBytes = stockService.generateSalesCalculationExcel(dateList, petrolPumpId);
        }

        // ✅ If both are null or empty → no files to return
        if ((dsrBytes == null || dsrBytes.length == 0) && (salesCalcBytes == null || salesCalcBytes.length == 0)) {
            return ResponseEntity.badRequest()
                    .body(Collections.singletonMap("message", "No data available to generate Excel files."));
        }

        // ✅ Create ZIP only with non-empty files
        ByteArrayOutputStream zipOutputStream = new ByteArrayOutputStream();
        try (ZipOutputStream zos = new ZipOutputStream(zipOutputStream)) {

            if (dsrBytes != null && dsrBytes.length > 0) {
                ZipEntry dsrEntry = new ZipEntry("dsr.xlsx");
                zos.putNextEntry(dsrEntry);
                zos.write(dsrBytes);
                zos.closeEntry();
            }

            if (salesCalcBytes != null && salesCalcBytes.length > 0) {
                ZipEntry salesEntry = new ZipEntry("sales_calculation.xlsx");
                zos.putNextEntry(salesEntry);
                zos.write(salesCalcBytes);
                zos.closeEntry();
            }
        }

        ByteArrayResource resource = new ByteArrayResource(zipOutputStream.toByteArray());

        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=dsr_and_sales.zip")
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .body(resource);
    }



    @GetMapping("/getstocklevels")
    public ResponseEntity<?> getAllStockLevels(@RequestParam Integer petrolPumpId){
        try {
            Map<String,Object> response = stockService.getMonthlyGroupedFuelStockLogs(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/getstockvariationdetails")
    public ResponseEntity<?> getAllStockVariationDetails(@RequestParam Integer petrolPumpId, @RequestParam String date){
        try {
            Map<String,Object> response = stockService.getGroupedFuelStockLogResponse(petrolPumpId,date);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/exportstocklogexcel")
    public ResponseEntity<?> downloadFuelStockLogsExcel(
            @RequestParam Integer petrolPumpId,
            @RequestParam String fromDate,
            @RequestParam String toDate) throws IOException {

        try {
            ByteArrayInputStream in = stockService.generateFuelStockLogExcel(petrolPumpId, fromDate, toDate);

            HttpHeaders headers = new HttpHeaders();
            headers.add("Content-Disposition", "attachment; filename=fuel-stock-log.xlsx");

            return ResponseEntity.ok()
                    .headers(headers)
                    .contentType(MediaType.APPLICATION_OCTET_STREAM)
                    .body(in.readAllBytes());
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_FUEL_STOCK_LOG_DATA_FOUND_FOR_THE_GIVEN_DATE_AND_PETROL_PUMP)){
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/dsrDetails")
    public ResponseEntity<Map<String, Object>> getAllFuelDetails(
            @RequestParam Integer petrolPumpId,
            @RequestParam String date) {
        try {
            Map<String, Object> response = stockService.getAllFuelDetails(petrolPumpId, date);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(
                    Map.of(
                            EfuelConstants.MESSAGE, ex.getMessage(),
                            EfuelConstants.STATUS, EfuelConstants.ERROR
                    )
            );
        } catch (RuntimeException ex) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(
                    Map.of(
                            EfuelConstants.MESSAGE, ex.getMessage(),
                            EfuelConstants.STATUS, EfuelConstants.ERROR
                    )
            );
        } catch (Exception ex) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(
                    Map.of(
                            EfuelConstants.MESSAGE, "Internal server error: " + ex.getMessage(),
                            EfuelConstants.STATUS, EfuelConstants.ERROR
                    )
            );
        }
    }

}
