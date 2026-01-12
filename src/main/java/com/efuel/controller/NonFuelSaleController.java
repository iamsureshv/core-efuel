package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.NonFuelSaleInput;
import com.efuel.service.NonFuelSaleService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("efuel/nonfuelsale")
@RequiredArgsConstructor
public class NonFuelSaleController {

    private final NonFuelSaleService nonFuelSaleService;




    @PostMapping("/uploadNonFuelSaleExcel")
    public ResponseEntity<String> uploadNonFuelSaleExcel(
            @RequestPart("file") MultipartFile file, @RequestParam Integer petrolPumpId) {
        try {
            String message = nonFuelSaleService.uploadNonFuelSaleExcel(file, petrolPumpId);
            return ResponseEntity.ok(message);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity
                    .badRequest()
                    .body("Failed to upload Non-Fuel Sales Excel: " + e.getMessage());
        }
    }


    /*
     * This api for create non-fuel sale
     */
    @PostMapping("/createnonfuelsale")
    public ResponseEntity<?> createNonFuelSale(@RequestBody List<NonFuelSaleInput> noneFuelSaleInputs){
        try {
            nonFuelSaleService.createNonFuelSale(noneFuelSaleInputs);
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, EfuelConstants.NON_FUEL_SALE_CREATED_SUCCESSFULLY));
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     * This api for get all sold non-fuel product list in specific day by specific customer attendant
     */
    @GetMapping("/soldnonfuelproduct")
    public ResponseEntity<?> getAllSoldNonFuelProducts(@RequestParam(required = false) Integer userId, @RequestParam(required = false) Integer petrolPumpId, @RequestParam(required = false) String soldDate){
        try {
            return ResponseEntity.ok(nonFuelSaleService.getCategoryWiseSales(userId, petrolPumpId, soldDate));
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     * This api for get non-fuel sold date by user id
     */
    @GetMapping("/dates")
    public ResponseEntity<?> getAllDatesOfYear(@RequestParam Integer userId) {
        try {
            Map<String, Object> responses = nonFuelSaleService.getMonthYearWithDates(userId);
            return ResponseEntity.ok(responses);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    /*
     * This api for edit non-fuel sale quanntity
     */
    @PutMapping("editnonfuelsalequantity")
    public ResponseEntity<?> editNonFuelSaleQuantity(@RequestBody List<NonFuelSaleInput> nonFuelSaleInputs){
        try {
            Map<String, Object> response = nonFuelSaleService.editQuantity(nonFuelSaleInputs);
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
     * This api for get all sold non-fuel product list in specific day and petrolpump id
     */
    @GetMapping("/soldallnonfuelproduct")
    public ResponseEntity<?> getAllSoldNonFuelProduct(@RequestParam(required = false) Integer petrolPumpId, @RequestParam(required = false) String soldDate){
        try {
            return ResponseEntity.ok(nonFuelSaleService.getCategoryWiseNonFuelSaleForSale(petrolPumpId, soldDate));
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     * This api for get all sold non-fuel product list for customer attendance dashboard petrolpump id
     */
    @GetMapping("/getAllMonthWiseNonFuelSale")
    public ResponseEntity<?> getAllMonthWiseNonFuelSale(@RequestParam(required = false) Integer petrolPumpId){
        try {
            return ResponseEntity.ok(nonFuelSaleService.getLastMonthsWiseNonFuelSalesSummary(petrolPumpId));
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


}
