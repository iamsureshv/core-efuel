package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.service.SaleService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/efuel/sales")
@RequiredArgsConstructor
public class SalesController {

    private final SaleService saleService;


    @GetMapping("/getallyesterdaysales")
    public ResponseEntity<?> getAllYesterDaySales(@RequestParam Integer petrolPumpId, @RequestParam String saleDate, @RequestParam String fuelType){
        try {
            Map<String,Object> response = saleService.getYesterDaySale(petrolPumpId, saleDate, fuelType);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/getallsalesbydate")
    public ResponseEntity<?> getAllSaleByDate(@RequestParam Integer petrolPumpId){
        try {
            Map<String,Object> response = saleService.getAllSaleMonthYearWithDates(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/fuelrevenudetails")
    public ResponseEntity<?> getFuelStatus(@RequestParam Integer petrolPumpId) {
        try {
            Map<String, Object> revenueStatus = saleService.getFuelRevenueAndVolumeStatus(petrolPumpId);
            return ResponseEntity.ok(revenueStatus);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/getLastSixMonthsSaleDates")
    public ResponseEntity<?> getLastSixMonthDsrList(@RequestParam Integer petrolPumpId) {
        try {
            Map<String, List<Map<String, Object>>> revenueStatus = saleService.getLastSixMonthsSaleDates(petrolPumpId);
            return ResponseEntity.ok(revenueStatus);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }
}
