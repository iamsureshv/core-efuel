package com.efuel.controller;

import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.response.*;
import com.efuel.service.ExpenseService;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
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


    @PutMapping("/updatedgfuel")
    public ResponseEntity<Map<String, String>> updateDgFuel(
            @RequestParam Integer expenseId,
            @RequestPart("dgFuellingInput") String dgFuellingInputJson,
            @RequestPart(value = "receiptImage", required = false) MultipartFile receiptImage,
            @RequestPart(value = "fillingVideo", required = false) MultipartFile fillingVideo) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            DGFuelingInput dgFuellingInput = objectMapper.readValue(dgFuellingInputJson, DGFuelingInput.class);

            expenseService.updateDGFuelling(expenseId, dgFuellingInput, receiptImage, fillingVideo);

            Map<String, String> response = new HashMap<>();
            response.put("message", "DG fuel record updated successfully");
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            Map<String, String> error = new HashMap<>();
            error.put("message", "Failed to update DG fuel record: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(error);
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


    @PutMapping("/updateotherexpenses")
    public ResponseEntity<Map<String, String>> updateOtherExpenses(
            @RequestParam Integer expenseId,
            @RequestPart("otherExpensesInput") String otherExpensesInputJson,
            @RequestPart(value = "billImage", required = false) List<MultipartFile> billImage) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            AddOtherExpensesInput otherExpensesInput = objectMapper.readValue(otherExpensesInputJson, AddOtherExpensesInput.class);

            expenseService.updateOtherExpenses( expenseId,otherExpensesInput, billImage);
            Map<String, String> response = new HashMap<>();
            response.put("message", "Other expenses updated successfully");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", "Failed to update other expenses: " + e.getMessage());
            return ResponseEntity.badRequest().body(errorResponse);
        }
    }


    @GetMapping("/getotherexpenses")
    public ResponseEntity<ExpenseDetailsResponse> getExpenseDetails(@RequestParam Integer expenseId,@RequestParam  Integer petrolPumpId) {
        ExpenseDetailsResponse response = expenseService.getExpenseDetails(expenseId,petrolPumpId);
        return ResponseEntity.ok(response);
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
            @RequestParam Integer petrolPumpId) throws Exception {

        MediaExpenseResponse response = expenseService.getMediaExpense(expenseId, petrolPumpId);
        return ResponseEntity.ok(response);
    }


    @DeleteMapping("/expensedelete")
    public ResponseEntity<Map<String, String>> deleteExpense(@RequestParam Integer expenseId) {
        try {
            expenseService.deleteExpenseById(expenseId);

            Map<String, String> response = new HashMap<>();
            response.put("message", "Record deleted successfully");

            return ResponseEntity.ok(response);

        } catch (EntityNotFoundException e) {
            Map<String, String> response = new HashMap<>();
            response.put("message", "Expense not found with ID: " + expenseId);
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(response);
        } catch (Exception e) {
            Map<String, String> response = new HashMap<>();
            response.put("message", "Error deleting expense: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
        }
    }

}
