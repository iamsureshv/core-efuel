package com.efuel.controller;

import com.amazonaws.services.applicationdiscovery.model.ResourceNotFoundException;
import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.CreditDetails;
import com.efuel.model.CreditRequestType;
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
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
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
                                              @RequestParam String creditReqType) {
        try {
            List<Map<String, Object>> creditDetails = creditService.getCreditDetailsByUserOrCustomer(userId, customerId, creditReqType);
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
                                           @RequestBody List<CreditApproveInput> approvals,
                                           @RequestParam(required = false) String remarks,
                                           @RequestParam boolean approve,
                                           @RequestParam Integer approverId) {
        try {
            CreditApprovalResponse response = creditService.approveCredit(customerId, approvals, remarks, approve, approverId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            Map<String, String> errorResponse = new HashMap<>();
            errorResponse.put("message", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(errorResponse);
        }
    }

    @DeleteMapping("/deletecredits")
    public ResponseEntity<?> deleteCreditsByCustomerAndDate(
            @RequestParam("customerId") Integer customerId,
            @RequestParam("createdDate") String createdDate) {
        try {
            creditService.deleteCreditsByCustomerAndDate(customerId, createdDate);
            return ResponseEntity.ok(Collections.singletonMap("message", "Credit details deleted successfully."));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "Error deleting credit details."));
        }
    }


    @GetMapping("/search")
    public ResponseEntity<?> searchCustomers(@RequestParam(required = false) String name) {
        try {
            List<CustomerResponse> customers;

            if (name != null && !name.trim().isEmpty()) {
                customers = creditService.searchCustomersByNameOrCompanyName(name);
            } else {
                customers = creditService.getAllCustomers();
            }

            return ResponseEntity.ok(customers);
        } catch (IllegalArgumentException e) {
            log.error("Invalid Input: {}", e.getMessage());
            return ResponseEntity.badRequest().body(Collections.singletonMap("message", e.getMessage()));
        } catch (EntityNotFoundException e) {
            log.warn("Customer Not Found: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("message", e.getMessage()));
        } catch (Exception e) {
            log.error("Unexpected error: ", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("message", "An unexpected error occurred. Please try again later."));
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
            @RequestPart(value = "driverPhoto", required = false) MultipartFile driverPhoto,
            @RequestPart(value = "receiptPhoto", required = false) MultipartFile receiptPhoto) throws Exception {

        try {
            ObjectMapper objectMapper = new ObjectMapper();
            List<CreditCompleteInput> inputList = Arrays.asList(objectMapper.readValue(creditData, CreditCompleteInput[].class));

            String response = creditService.completeCreditRequests(
                    customerId,
                    inputList,
                    driverPhoto,
                    receiptPhoto);

            return ResponseEntity.ok(Collections.singletonMap("message", response));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap("error", e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "An unexpected error occurred"));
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

}
