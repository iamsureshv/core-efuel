package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.response.*;
import com.efuel.service.ExpenseService;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/efuel/expense")
@RequiredArgsConstructor
public class ExpenseController {

    private final ExpenseService expenseService;

    @PostMapping("/adddgfuel")
    public ResponseEntity<Map<String, String>> addDgFuel(
            @RequestPart("dgFuellingInput") String dgFuellingInputJson,
            @RequestPart(value = "receiptImage",required = false) MultipartFile receiptImage) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            DGFuelingInput dgFuellingInput = objectMapper.readValue(dgFuellingInputJson, DGFuelingInput.class);

            expenseService.saveDGFuelling(dgFuellingInput, receiptImage);

            Map<String, String> response = new HashMap<>();
            response.put("message", "DG fuel added successfully");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", "Failed to add DG fuel: " + e.getMessage());
            return ResponseEntity.badRequest().body(errorResponse);
        }
    }


    @PutMapping("/updatedgfuel")
    public ResponseEntity<Map<String, String>> updateDgFuel(
            @RequestParam Integer expenseId,
            @RequestPart("dgFuellingInput") String dgFuellingInputJson,
            @RequestPart(value = "receiptImage", required = false) MultipartFile receiptImage) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            DGFuelingInput dgFuellingInput = objectMapper.readValue(dgFuellingInputJson, DGFuelingInput.class);

            expenseService.updateDGFuelling(expenseId, dgFuellingInput, receiptImage);

            Map<String, String> response = new HashMap<>();
            response.put(EfuelConstants.MESSAGE, "DG fuel record updated successfully");
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            Map<String, String> error = new HashMap<>();
            error.put(EfuelConstants.MESSAGE, "Failed to update DG fuel record: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(error);
        }
    }


    @GetMapping("/dgfuellist")
    public ResponseEntity<?> getAllDGFuels(@RequestParam Integer petrolPumpId) {
        try {
            List<MonthlyDGFuelingResponse> dgFuelList = expenseService.getAllDGFuelings(petrolPumpId);
            System.out.println("Controller Response: " + dgFuelList); // Debug log to verify response
            return ResponseEntity.ok(dgFuelList);
        } catch (Exception e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", "Failed to fetch DG Fuel records: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(errorResponse);
        }
    }



    @PostMapping("/addotherexpenses")
    public ResponseEntity<Map<String, String>> addOtherExpenses(
            @RequestPart("otherExpensesInput") String otherExpensesInputJson,
            @RequestPart(value = "billImage",required = false)  List<MultipartFile> billImage) {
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
    public ResponseEntity<?> getExpenseDetails(@RequestParam Integer expenseId, @RequestParam Integer petrolPumpId) {
        try {
            ExpenseDetailsResponse response = expenseService.getExpenseDetails(expenseId, petrolPumpId);
            return ResponseEntity.ok(response);
        } catch (EntityNotFoundException ex) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap("message", "Expense not found"));
        } catch (Exception ex) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("message", "Failed to fetch expense details"));
        }
    }


    @GetMapping("/otherexpenselist")
    public ResponseEntity<?> getOtherExpenseList(@RequestParam Integer petrolPumpId) {
        try {
            List<MonthlyOtherExpenseResponse> dgFuelList = expenseService.getOtherExpenseList(petrolPumpId);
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


    @GetMapping(value = "/generateexpensereport")
    public ResponseEntity<?> exportToExcel(
            @RequestParam Integer petrolPumpId,
            @RequestParam String startDate,
            @RequestParam String endDate,
            @RequestParam String type
    ) {
        try {
            if (EfuelConstants.MONTHLY_EXPENSE.equalsIgnoreCase(type)){
                byte[] generateExcel = expenseService.exportExpenseDetailsToExcel(petrolPumpId, startDate, endDate);
                ByteArrayResource resource = new ByteArrayResource(generateExcel);

                HttpHeaders headers = new HttpHeaders();
                headers.add(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=expense_details.xlsx");

                return ResponseEntity.ok()
                        .headers(headers)
                        .contentType(MediaType.MULTIPART_FORM_DATA)
                        .body(resource);
            }else if (EfuelConstants.MONTHLY_EXPENSE_PROOF.equalsIgnoreCase(type)){
                byte[] generateExcel = expenseService.exportExpenseDetailsToPdf(petrolPumpId, startDate, endDate);
                ByteArrayResource resource = new ByteArrayResource(generateExcel);

                HttpHeaders headers = new HttpHeaders();
                headers.add(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=expense_details_proof.pdf");
                return ResponseEntity.ok()
                        .headers(headers)
                        .contentType(MediaType.MULTIPART_FORM_DATA)
                        .body(resource);
            }else {
                throw new IllegalArgumentException("Invalid expense type: " + type);
            }
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_EXPENSE_DATA_FOUND_FOR_THE_GIVEN_DATE_RANGE)){
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }

    }


    @GetMapping("/getpendingexpense")
    public ResponseEntity<?> getAllPendingExpenseDetails(@RequestParam Integer petrolPumpId){
        try {
            Map<String, Object> response = expenseService.getAllPendingExpenseDetails(petrolPumpId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PutMapping("/approveorrejectpendingexpense")
    public ResponseEntity<?> approveOrRejectAllPendingExpense(@RequestParam Integer expenseId, @RequestParam String action, @RequestParam Integer approverId, @RequestParam(required = false) String rejectionReason) throws Exception {
        try {
            Map<String, Object> response = expenseService.approveOrRejectExpenseDetails(expenseId, action,approverId, rejectionReason);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

}
