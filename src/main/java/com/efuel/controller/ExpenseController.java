package com.efuel.controller;

import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.response.DGFuelingResponse;
import com.efuel.response.MediaExpenseResponse;
import com.efuel.response.MonthlyDGFuelingResponse;
import com.efuel.response.MonthlyOtherExpenseResponse;
import com.efuel.service.ExpenseService;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/efuel")
@RequiredArgsConstructor
public class ExpenseController {

    private final ExpenseService expenseService;

    @PostMapping("/adddgfuel")
    public ResponseEntity<Map<String, String>> addDgFuel(
            @RequestPart("dgFuellingInput") String dgFuellingInputJson,
            @RequestPart("receiptImage") MultipartFile receiptImage,
            @RequestPart("fillingVideo") MultipartFile fillingVideo) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            DGFuelingInput dgFuellingInput = objectMapper.readValue(dgFuellingInputJson, DGFuelingInput.class);

            expenseService.saveDGFuelling(dgFuellingInput, receiptImage, fillingVideo);

            Map<String, String> response = new HashMap<>();
            response.put("message", "dg fuel added successfully");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", "Failed to add dg fuel: " + e.getMessage());
            return ResponseEntity.badRequest().body(errorResponse);
        }
    }


    @GetMapping("/dgfuellist")
    public ResponseEntity<?> getAllDGFuels() {
        try {
            List<MonthlyDGFuelingResponse> dgFuelList = expenseService.getAllDGFuelings();
            return ResponseEntity.ok(dgFuelList);
        } catch (RuntimeException e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", e.getMessage());
            return ResponseEntity.badRequest().body(errorResponse);
        }
    }

    @PostMapping("/addotherexpenses")
    public ResponseEntity<Map<String, String>> addOtherExpenses(
            @RequestPart("otherExpensesInput") String otherExpensesInputJson,
            @RequestPart("billImage") List<MultipartFile> billImage) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            AddOtherExpensesInput otherExpensesInput = objectMapper.readValue(otherExpensesInputJson, AddOtherExpensesInput.class);

            expenseService.saveOtherExpenses(otherExpensesInput, billImage);
            Map<String, String> response = new HashMap<>();
            response.put("message", "Other expenses added successfully");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", "Failed to add other expenses: " + e.getMessage());
            return ResponseEntity.badRequest().body(errorResponse);
        }
    }


    @GetMapping("/otherexpenselist")
    public ResponseEntity<?> getOtherExpenseList() {
        try {
            List<MonthlyOtherExpenseResponse> dgFuelList = expenseService.getOtherExpenseList();
            return ResponseEntity.ok(dgFuelList);
        } catch (RuntimeException e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", e.getMessage());
            return ResponseEntity.badRequest().body(errorResponse);
        }
    }


    @GetMapping("/pendingapproveldgfuel")
    public ResponseEntity<MediaExpenseResponse> getMediaExpense(
            @RequestParam Integer expenseId,
            @RequestParam Integer petrolPumpId) {

        MediaExpenseResponse response = expenseService.getMediaExpense(expenseId, petrolPumpId);
        return ResponseEntity.ok(response);
    }

}
