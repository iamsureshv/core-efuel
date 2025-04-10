package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.FuelStockInput;
import com.efuel.input.NonFuelStockInput;
import com.efuel.service.StockService;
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

    private final StockService stockService;

    @GetMapping("/getAllStock")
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


    @GetMapping("/getAllNonFuelStock")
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

    @PostMapping("/removeFuelStock")
    public ResponseEntity<?> removeFuelStock(@RequestBody FuelStockInput fuelStockInput){
        try {
            Map<String, Object> response = stockService.inactiveFuelStock(fuelStockInput);
            return ResponseEntity.ok(response);

        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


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

    @PostMapping("/removeNonFuelStock")
    public ResponseEntity<?> removeNonFuelStock(@RequestBody NonFuelStockInput nonFuelStockInput){
        try {
            Map<String, Object> response = stockService.inactiveNonFuelStock(nonFuelStockInput);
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
