package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.FuelStockInput;
import com.efuel.service.FuelStockService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.Map;

@RestController
@RequestMapping("/efuel/stock")
@RequiredArgsConstructor
public class StockController {

    private final FuelStockService fuelStockService;

    @GetMapping("/getAllStock")
    public ResponseEntity<?> getAllStock(@RequestParam Integer petrolPumpId){
        try {
            Map<String,Object> response = fuelStockService.getFuelStock(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/getAllNonFuelStock")
    public ResponseEntity<?> getAllNonFuelStock(@RequestParam Integer petrolPumpId){
        try {
            Map<String,Object> response = fuelStockService.getAllNonFuelStock(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @PostMapping("/addFuelStock")
    public ResponseEntity<?> addFuelStock(@RequestBody FuelStockInput fuelStockInput){
        try {
            Map<String, Object> response = fuelStockService.createFuelStock(fuelStockInput);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @PostMapping("/updateFuelStock")
    public ResponseEntity<?> updateFuelStock(@RequestBody FuelStockInput fuelStockInput){
        try {
            Map<String, Object> response = fuelStockService.updateFuelStock(fuelStockInput);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PostMapping("/removeFuelStock")
    public ResponseEntity<?> removeFuelStock(@RequestBody FuelStockInput fuelStockInput){
        try {
            Map<String, Object> response = fuelStockService.inactiveFuelStock(fuelStockInput);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

}
