package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.service.StockService;
import com.efuel.service.TankService;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.Collections;
import java.util.List;
import java.util.Map;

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
    @PostMapping("/addFuelStock")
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
    @PostMapping("/updateFuelStock")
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
    @PostMapping("/addNonFuelStock")
    public ResponseEntity<?> addNonFuelStock(@RequestBody NonFuelStockInput nonFuelStockInput){
        try {
            Map<String, Object> response = stockService.createNonFuelStock(nonFuelStockInput);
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
     * This api for update non-fuel stock
     */
    @PostMapping("/updateNonFuelStock")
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
    @DeleteMapping("/removeStock")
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
    public ResponseEntity<?> getAllTankByFuelAndPetrolPumpId(@RequestParam Integer petrolPumpId, @RequestParam String fuelType, @RequestParam @DateTimeFormat(pattern = "dd-MM-yyyy") String yesterdayDate){
        try {
            Map<String,Object> response = stockService.getTankAndFuelStockLogByDate(petrolPumpId,fuelType,yesterdayDate);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    //todo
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
            @RequestPart("dailySalesData") String dailySalesJson,
            @RequestPart("dailySalesReportImage") MultipartFile imageFile
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));

            DailySalesInput salesInput = objectMapper.readValue(dailySalesJson, DailySalesInput.class);
            salesInput.setPetrolPumpId(petrolPumpId);
            salesInput.setUserId(userId);

            String message = stockService.saveDailySalesData(salesInput, imageFile);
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

    @PutMapping(value = "/updatedsr", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> updateSalesReport(
            @RequestParam("salesId") Integer salesId,
            @RequestParam("date") @DateTimeFormat(pattern = "dd-MM-yyyy") String date,
            @RequestPart("dailySalesData") String dailySalesJson,
            @RequestPart(value = "dailySalesReportImage", required = false) MultipartFile imageFile
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));

            DailySalesInput salesInput = objectMapper.readValue(dailySalesJson, DailySalesInput.class);
            salesInput.setId(salesId);
            salesInput.setDate(date);

            String message = stockService.updateDailySalesData(salesInput, imageFile);
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, message));

        } catch (Exception e) {
            System.err.println("Error updating sales report: " + e.getMessage());

            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }


}
