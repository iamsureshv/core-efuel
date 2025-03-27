package com.efuel.controller;

import com.amazonaws.services.applicationdiscovery.model.ResourceNotFoundException;
import com.efuel.input.*;
import com.efuel.model.Customer;
import com.efuel.response.*;
import com.efuel.service.CreditService;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.fasterxml.jackson.datatype.jsr310.deser.LocalDateTimeDeserializer;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;

@RestController
@RequestMapping("/efuel")
@RequiredArgsConstructor
@Slf4j
public class CreditController {

    private final CreditService creditService;

    /*
   In this API  CA has to create the credits for manager/owner and he has to approve.During credit creation he used the
   details of company name, vehicle details and fuel details.
    */
    @PostMapping("/fuelcredit")
    public ResponseEntity<?> initiateCreditForFuel(@RequestBody List<FuelTypeCreditInput> requests) {
        try {
            creditService.initiateCreditForFuel(requests);
            return ResponseEntity.ok(Collections.singletonMap("message", "Credits initiated successfully"));
        } catch (RuntimeException e) {
            if (e.getMessage().contains("Duplicate vehicle number found")) {
                return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap("error", e.getMessage()));
            } else if (e.getMessage().contains("Invalid fuel type") || e.getMessage().contains("Invalid fill type")) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "Error credit initiating."));
            }
        }
    }


    @PostMapping("/nonfuelcredit")
    public ResponseEntity<?> initiateCreditForNonFuel(@RequestBody List<NonFuelTypeInput> requests) {
        try {
            creditService.initiateCreditForNonFuel(requests);
            return ResponseEntity.ok(Collections.singletonMap("message", "Credits initiated successfully."));
        } catch (RuntimeException e) {
            if (e.getMessage().contains("Duplicate vehicle number found")) {
                return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap("error", e.getMessage()));
            } else if (e.getMessage().contains("Invalid fuel type") || e.getMessage().contains("Invalid fill type")) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "Error initiating credits."));
            }
        }
    }

    @GetMapping("/getcreditdetails")
    public ResponseEntity<?> getCreditDetails(@RequestParam(required = false) Integer userId,
                                              @RequestParam(required = false) Integer customerId,
                                              @RequestParam(required = false) String creditReqType,
                                              @RequestParam(required = false) @DateTimeFormat(pattern = "dd-MM-yyyy HH:mm") LocalDateTime createdDate,
                                              @RequestParam(required = false) Integer creditId) {
        try {
            List<Map<String, Object>> creditDetails = creditService.getCreditDetailsByUserOrCustomer(userId, customerId, creditReqType, createdDate,creditId);
            return ResponseEntity.ok(creditDetails);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", "No data found for the given criteria."));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "An unexpected error occurred."));
        }
    }

    @PutMapping("/creditapprove")
    public ResponseEntity<?> approveCredit(@RequestParam(required = false) Integer customerId,
                                           @RequestBody(required = false) List<CreditApproveInput> approvals,
                                           @RequestParam(required = false) String remarks,
                                           @RequestParam boolean approve,
                                           @RequestParam Integer approverId) {
        try {
            creditService.approveCredit(customerId, approvals, remarks, approve, approverId);
            String successMessage = approve ? "Credit approved successfully." : "Credit rejected successfully.";
            return ResponseEntity.ok(Collections.singletonMap("message", successMessage));
        } catch (RuntimeException e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(errorResponse);
        }
    }


    @DeleteMapping("/deletecredits")
    public ResponseEntity<Map<String, String>> deleteCreditsByCustomerAndIds(
            @RequestParam("customerId") Integer customerId,
            @RequestBody List<CreditApproveInput> creditInputs) {
        try {
            log.info("Received request to delete credits for customerId: {}, with inputs: {}", customerId, creditInputs);
            creditService.deleteCreditsByCustomerAndIds(customerId, creditInputs);
            Map<String, String> response = new HashMap<>();
            response.put("message", "Credit details deleted successfully.");
            return ResponseEntity.ok(response);

        } catch (ResourceNotFoundException e) {
            log.error("Resource not found: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));

        } catch (IllegalArgumentException e) {
            log.error("Invalid input: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));

        } catch (RuntimeException e) {
            log.error("Error deleting credits: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "Error deleting credit details."));
        }
    }



    @GetMapping("/search")
    public ResponseEntity<?> searchCustomers(@RequestParam(required = false) String name,
                                             @RequestParam(required = false) String creditReqType,
                                             @RequestParam(required = false) String month,
                                             @RequestParam(required = false) String status) {
        try {
            List<CustomerResponse> customers;
            if ((name == null || name.trim().isEmpty()) &&
                    (creditReqType == null || creditReqType.trim().isEmpty()) &&
                    (month == null || month.trim().isEmpty()) &&
                    (status == null || status.trim().isEmpty())) {
                customers = creditService.getAllCustomers();
            } else if (name != null && !name.trim().isEmpty()) {
                customers = creditService.searchCustomersByNameOrCompanyName(name);
            } else {
                customers = creditService.searchCustomersByFilters(creditReqType, month, status);
            }
            return ResponseEntity.ok(customers);
        } catch (IllegalArgumentException e) {
            log.error("Invalid Input: {}", e.getMessage());
            return ResponseEntity.badRequest().body(Collections.singletonMap("message", e.getMessage()));
        } catch (EntityNotFoundException e) {
            log.warn("Customer Not Found: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("message", "No customers found for the given criteria."));
        } catch (Exception e) {
            log.error("Unexpected error: ", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("message", "An unexpected error occurred. Please try again later."));
        }
    }

    @GetMapping("/getcreditlist")
    public ResponseEntity<?> getCreditDetails(@RequestParam(required = false) Integer customerId,
                                              @RequestParam(required = false) String creditReqType,
                                              @RequestParam(required = false) Integer creditId,
                                              @RequestParam(required = false) String status,
                                              @RequestParam(required = false) String month) {
        try {
            YearMonth parsedMonth = null;
            if (month != null) {
                try {
                    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy").withLocale(Locale.ENGLISH);
                    parsedMonth = YearMonth.parse(month, formatter);
                } catch (DateTimeParseException e) {
                    throw new IllegalArgumentException("Invalid month format. Expected format: 'MMMM-yyyy' (e.g., 'March-2025')");
                }
            }
            List<Map<String, Object>> creditDetails = creditService.getCreditDetails(customerId, creditReqType, creditId, status, parsedMonth);
            return ResponseEntity.ok(creditDetails);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", "No data found for the given criteria."));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", e.getMessage()));
        }
    }

    @PostMapping("/add")
    public ResponseEntity<?> addCustomerAndVehicles(
            @RequestParam("userId") Integer userId,
            @RequestPart(value = "customerDetail", required = true) String customerDetailInput,
            @RequestPart(value = "identityProofFile", required = false) MultipartFile identityProofFile,
            @RequestPart(value = "blankChequeFile", required = false) MultipartFile blankChequeFile,
            @RequestPart(value = "vehicles", required = false) String vehiclesJson) {

        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.configure(DeserializationFeature.READ_ENUMS_USING_TO_STRING, true);
            JavaTimeModule javaTimeModule = new JavaTimeModule();
            javaTimeModule.addDeserializer(LocalDateTime.class, new LocalDateTimeDeserializer(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSSSSS")));
            objectMapper.registerModule(javaTimeModule);
            CustomerVehicleInput request = objectMapper.readValue(customerDetailInput, CustomerVehicleInput.class);
            request.setIdentityProofFile(identityProofFile);
            request.setBlankChequeFile(blankChequeFile);

            if (vehiclesJson != null && !vehiclesJson.isEmpty()) {
                List<VehicleInput> vehicleInputs = objectMapper.readValue(vehiclesJson, new TypeReference<List<VehicleInput>>() {});
                request.setVehicles(vehicleInputs);
            }
            Customer savedCustomer = creditService.addCustomerAndVehicles(userId, request);
            String successMessage = "Credit customer " + savedCustomer.getName() + "  and their vehicles were added successfully.";
            return ResponseEntity.ok(Collections.singletonMap("message", successMessage));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            log.error("Error adding customer and vehicles", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", e.getMessage()));
        }
    }


    @GetMapping("/approved")
    public ResponseEntity<List<ApprovedMonthResponse>> getApprovedRequests() {
        List<ApprovedMonthResponse> approvedRequests = creditService.getApprovedRequests();
        return ResponseEntity.ok(approvedRequests);
    }

    @PostMapping(value = "/complete", consumes = "multipart/form-data")
    public ResponseEntity<?> completeCreditRequests(
            @RequestParam Integer customerId,
            @RequestPart(value = "creditData") String creditData,
            @RequestPart(value = "driverPhotos", required = false) List<MultipartFile> driverPhotos,
            @RequestPart(value = "receiptPhotos", required = false) List<MultipartFile> receiptPhotos,
            @RequestParam(required = false) String remarks) {

        try {
            ObjectMapper objectMapper = new ObjectMapper();
            List<CreditCompleteInput> inputList = Arrays.asList(
                    objectMapper.readValue(creditData, CreditCompleteInput[].class)
            );

            log.debug("Parsed input list: {}", inputList);
            String response = creditService.completeCreditRequests(
                    customerId,
                    inputList,
                    driverPhotos,
                    receiptPhotos,remarks
            );
            return ResponseEntity.ok(Collections.singletonMap("message", response));

        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));
        }catch (Exception e) {
           log.error("Error processing credit request", e);
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(Collections.singletonMap("error", e.getMessage()));
    }

}


    @GetMapping("/rejectedremarks")
    public ResponseEntity<?> getRejectedRemarks(
            @RequestParam(required = false) Integer customerId,
            @RequestParam(required = false) List<Integer> creditIds,
            @RequestParam(required = false) Integer advanceSalaryId
    ) {
        try {
            if (advanceSalaryId != null && (creditIds == null || creditIds.isEmpty())) {
                String advanceSalaryRemarks = creditService.getRejectedRemarksByAdvanceSalaryId(advanceSalaryId);
                return ResponseEntity.ok(Collections.singletonMap("advanceSalaryRemarks", advanceSalaryRemarks));
            } else if (creditIds != null && !creditIds.isEmpty() && advanceSalaryId == null) {
                String creditRemarks = creditService.getRejectedRemarkByCreditIds(creditIds, customerId);
                return ResponseEntity.ok(Collections.singletonMap("creditRemarks", creditRemarks));
            } else {
                throw new IllegalArgumentException("Provide either creditIds or advanceSalaryId.");
            }
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (IllegalStateException | IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            log.error("Unexpected error while fetching remarks: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Error occurred while fetching remarks."));
        }
    }




    @GetMapping("/fuelcreditapproveddetails")
    public ResponseEntity<?> getFuelCreditApprovedDetails(@RequestParam Integer customerId) {
        try {
            List<CreditCompletedDetailResponse> response = creditService.fetchApprovedFuelCreditDetails(customerId);
            return ResponseEntity.ok(response);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "An unexpected error occurred"));
        }
    }


    @GetMapping("/nonfuelcreditapproveddetails")
    public ResponseEntity<?> getNonFuelCreditApprovedDetails(@RequestParam Integer customerId) {
        try {
            List<CreditCompleteResponseNonFuel> response = creditService.fetchApprovedNonFuelCreditDetails(customerId);
            return ResponseEntity.ok(response);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "An unexpected error occurred"));
        }
    }


    @GetMapping("/getcreditdetailsafterapprove")
    public ResponseEntity<?> getCreditDetailsAfterApprove(@RequestParam(required = false) Integer userId,
                                              @RequestParam(required = false) Integer customerId,
                                              @RequestParam String creditReqType) {
        try {
            List<Map<String, Object>> creditDetails = creditService.getCreditDetailsAfterApproveByUserOrCustomer(userId, customerId, creditReqType);
            return ResponseEntity.ok(creditDetails);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "An unexpected error occurred"));
        }
    }

    @PutMapping("/updatecreditsforfuel")
    public ResponseEntity<?> updateCreditsByCustomer(
            @RequestParam("customerId") Integer customerId,
            @RequestBody List<FuelTypeCreditInput> creditUpdateInputs) {
        try {
            creditService.updateCreditsByCustomer(customerId, creditUpdateInputs);
            return ResponseEntity.ok(Collections.singletonMap("message", "Credit details updated successfully."));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "Error updating credit details."));
        }
    }

    @PutMapping("/updatecreditsfornonfuel")
    public ResponseEntity<?> updateCreditsByCustomerForNonFuel(
            @RequestParam("customerId") Integer customerId,
            @RequestBody List<NonFuelTypeInput> creditUpdateInputs) {
        try {
            creditService.updateCreditsByCustomerForNonFuel(customerId, creditUpdateInputs);
            return ResponseEntity.ok(Collections.singletonMap("message", "Credit details updated successfully."));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "Error updating credit details."));
        }
    }

    @PostMapping("/advancesalary")
    public ResponseEntity<Map<String, String>> createAdvanceSalary(@RequestBody AdvanceSalaryInput advanceSalaryInput) {
        try {
            creditService.CreateAdvanceSalary(advanceSalaryInput);
            Map<String, String> response = new HashMap<>();
            response.put("message", "Advance Salary Request Created Successfully.");

            return ResponseEntity.ok(response);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "An unexpected error occurred"));
        }
    }


    @GetMapping("/creditsalary")
    public ResponseEntity<List<Map<String, Object>>> getCreditsAndAdvanceSalary() {
        List<Map<String, Object>> response = creditService.getCreditsAndAdvanceSalary();
        return ResponseEntity.ok(response);
    }


    @GetMapping("/getadvancesalary")
    public ResponseEntity<List<Map<String, Object>>> getAdvanceSalary(@RequestParam Integer requestId) {
        List<Map<String, Object>> response = creditService.getAdvanceSalary(requestId);
        return ResponseEntity.ok(response);
    }


    @PostMapping("/approveadvancesalary")
    public ResponseEntity<?> updateAdvanceSalaryStatus(@RequestParam Integer requestId,
                                                       @RequestParam Boolean isApproved,
                                                       @RequestParam(required = false) Double approvedAmount,
                                                       @RequestParam(required = false) String remarks,
                                                       @RequestParam Integer approverUserId) {
        try {
            Map<String, Object> response = creditService.updateAdvanceSalaryStatus(requestId, isApproved, approvedAmount, remarks, approverUserId);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", e.getMessage()));
        }
    }

    @DeleteMapping("/deleteadvancesalary")
    public ResponseEntity<?> deleteAdvanceSalary(@RequestParam Integer advanceSalaryId){
        creditService.deleteAdvanceSalary(advanceSalaryId);
        Map<String,String> response= new HashMap<>();
        response.put("message","Advance salary deleted successfully!");
        return ResponseEntity.ok(response);
    }


    @PutMapping("/updateadvancesalary")
    public ResponseEntity<?> updateAdvanceSalary( @RequestParam Integer advanceSalaryId ,@RequestBody AdvanceSalaryInput input) {
        try {
            Map<String, Object> response = creditService.updateAdvanceSalary(advanceSalaryId ,input);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", e.getMessage()));
        }
    }

    /**
     * Get the list of all advance salaries
     * Handles empty database, invalid data, and returns custom response fields.
     */
    @GetMapping("/listofadvancesalary")
    public ResponseEntity<List<AdvanceSalaryResponse>> getAdvanceSalaries() {
        try {
            List<AdvanceSalaryResponse> response = creditService.getAdvanceSalaryList();
            if (response.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NO_CONTENT).build();
            }
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(null);
        }
    }



}
