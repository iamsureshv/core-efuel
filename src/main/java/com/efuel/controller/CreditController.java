package com.efuel.controller;

import com.amazonaws.services.applicationdiscovery.model.ResourceNotFoundException;
import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.AdvanceSalary;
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
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.text.ParseException;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;

@RestController
@RequestMapping("/efuel/credit")
@Slf4j
public class CreditController {

    private final CreditService creditService;

    public CreditController(CreditService creditService) {
        this.creditService = creditService;
    }

    /*
    This API i created to get the price of the each fuel types.
     */

    @GetMapping("/pricedetails")
    public ResponseEntity<?> getDetailsByReqType(
            @RequestParam String reqType,
            @RequestParam(required = false) Integer petrolPumpId) {
        try {
            if (EfuelConstants.FUEL.equalsIgnoreCase(reqType)) {
                List<Map<String, Object>> fuelDetails = creditService.getAllFuelDetails(petrolPumpId);
                return ResponseEntity.ok(fuelDetails);
            } else if (EfuelConstants.NON_FUEL.equalsIgnoreCase(reqType)) {
                List<Map<String, Object>> productDetails = creditService.getAllProductDetails(petrolPumpId);
                return ResponseEntity.ok(productDetails);
            } else {
                return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.INVALID_REQUEST_TYPE));
            }
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }

    /*
   In this API  CA has to create the credits for manager/owner and he need to approve.During credit creation he used the
   details like customer name and vehicles details.
    */

    @PostMapping("/fuelcredit")
    public ResponseEntity<?> initiateCreditForFuel(@RequestBody List<FuelTypeCreditInput> requests) {
        try {
            creditService.initiateCreditForFuel(requests);
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, EfuelConstants.CREDIT_SUCCESSFULL));

        } catch (RuntimeException e) {
            String message = e.getMessage();
            System.err.println("Exception during fuel credit: " + message);

            if (message.contains(EfuelConstants.DUPLICATE_VEHICLE_NUMBER)) {
                return ResponseEntity.status(HttpStatus.CONFLICT)
                        .body(Collections.singletonMap(EfuelConstants.ERROR, message));

            } else if (message.contains(EfuelConstants.INVALID_FUEL_TYPE) || message.contains(EfuelConstants.INVALID_FILL_TYPE)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Collections.singletonMap(EfuelConstants.ERROR, message));

            } else if (message.contains(EfuelConstants.UNAUTHORIZED_CREATOR)) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Collections.singletonMap(EfuelConstants.ERROR, message));

            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                        .body(Collections.singletonMap(EfuelConstants.ERROR, message));
            }
        }
        catch (Exception e){
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }


/*
In this If customer attendant creates the credits it need to approve by manager/admin. If the credit created by
manager means it need to approve by admin, this method to create for non fuel credit.
 */
@PostMapping("/nonfuelcredit")
public ResponseEntity<?> initiateCreditForNonFuel(@RequestBody List<NonFuelTypeInput> requests) {
    try {
        creditService.initiateCreditForNonFuel(requests);
        return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, EfuelConstants.CREDIT_SUCCESSFULL));
    } catch (RuntimeException e) {
        String message = e.getMessage();
        if (message.contains(EfuelConstants.DUPLICATE_VEHICLE_NUMBER)) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap(EfuelConstants.ERROR, message));
        } else if (message.contains(EfuelConstants.INVALID_FUEL_TYPE) || message.contains(EfuelConstants.INVALID_FILL_TYPE)) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.ERROR, message));
        } else if (message.contains(EfuelConstants.UNAUTHORIZED_CREATOR)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Collections.singletonMap(EfuelConstants.ERROR, message));
        } else {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, message));
        }
    }

}



    /*
    This API will help to get the credit details,when customer attendant and manager credit creates it will be in a pending status.
     */
    @GetMapping("/getcreditdetails")
    public ResponseEntity<?> getCreditDetails(@RequestParam(required = false) Integer userId,
                                              @RequestParam(required = false) Integer customerId,
                                              @RequestParam(required = false) String creditReqType,
                                              @RequestParam(required = false) @DateTimeFormat(pattern = "dd-MM-yyyy HH:mm") LocalDateTime createdDate,
                                              @RequestParam(required = false) Integer creditId,
                                              @RequestParam(required = false) Integer petrolPumpId) {
        try {
            if (customerId == null || creditReqType == null || createdDate == null) {
                return ResponseEntity.badRequest()
                        .body(Collections.singletonMap(EfuelConstants.ERROR, "Missing required parameters: customerId, creditReqType, createdDate."));
            }

            List<Map<String, Object>> creditDetails = creditService.getCreditDetailsByUserOrCustomer(userId, customerId, creditReqType, createdDate,creditId,petrolPumpId);
            return ResponseEntity.ok(creditDetails);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.NO_DATA_FOUND));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.UNEXPECTED_ERORR_OCCURED));
        }
    }

    /*

     */
    @PutMapping("/creditapprove")
    public ResponseEntity<?> approveCredit(@RequestParam Integer customerId,
                                           @RequestBody(required = false) List<CreditApproveInput> approvals,
                                           @RequestParam(required = false) String remarks,
                                           @RequestParam boolean approve,
                                           @RequestParam Integer approverId) {
        try {
            System.err.println("enter into approve credit");
            // For rejection → remarks mandatory
            if (!approve && (remarks == null || remarks.trim().isEmpty())) {
                throw new RuntimeException("Remarks are mandatory for rejection.");
            }

            // For rejection → allow caller to only pass creditId(s) in body
            // But do NOT auto-create DTOs from customerId
            if (!approve && (approvals == null || approvals.isEmpty())) {
                throw new RuntimeException("At least one creditId must be provided for rejection.");
            }

            creditService.approveCredit(customerId, approvals, remarks, approve, approverId);

            String successMessage = approve ? EfuelConstants.CREDIT_APPROVED : EfuelConstants.CREDIT_REJECTED;
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, successMessage));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        } catch (ParseException e) {
            throw new RuntimeException(e);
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
            response.put(EfuelConstants.MESSAGE, EfuelConstants.CREDIT_DETAILS_DELETED);
            return ResponseEntity.ok(response);

        } catch (ResourceNotFoundException e) {
            log.error("Resource not found: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));

        } catch (IllegalArgumentException e) {
            log.error("Invalid input: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));

        } catch (RuntimeException e) {
            log.error("Error deleting credits: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.ERORR_DELETING_CREDITS));
        }
    }

    @GetMapping("/search")
    public ResponseEntity<?> searchCustomers(@RequestParam(required = false) String name,
                                             @RequestParam(required = false) String creditReqType,
                                             @RequestParam(required = false) String month,
                                             @RequestParam(required = false) String status,
                                             @RequestParam Integer petrolPumpId) {
        try {
            List<CustomerResponse> customers;
            if ((name == null || name.trim().isEmpty()) &&
                    (creditReqType == null || creditReqType.trim().isEmpty()) &&
                    (month == null || month.trim().isEmpty()) &&
                    (status == null || status.trim().isEmpty())) {
                customers = creditService.getAllCustomers(petrolPumpId);
            } else if (name != null && !name.trim().isEmpty()) {
                customers = creditService.searchCustomersByNameOrCompanyName(name);
            } else {
                customers = creditService.searchCustomersByFilters(creditReqType, month, status, petrolPumpId);
            }
            return ResponseEntity.ok(customers);
        } catch (IllegalArgumentException e) {
            log.error("Invalid Input: {}", e.getMessage());
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        } catch (EntityNotFoundException e) {
            log.warn("Customer Not Found: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE,EfuelConstants.NO_CUSTOMER_FOUND));
        } catch (Exception e) {
            log.error("Unexpected error: ", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, EfuelConstants.UNEXPECTED_ERORR_OCCURED));
        }
    }

    @GetMapping("/getcreditlist")
    public ResponseEntity<?> getCreditDetails(
            @RequestParam(required = false) Integer customerId,
            @RequestParam(required = false) String creditReqType,
            @RequestParam(required = false) Integer creditId,
            @RequestParam(required = false) Integer petrolPumpId,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String month) {

        try {
            YearMonth parsedMonth = null;

            if (month != null) {
                DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy").withLocale(Locale.ENGLISH);
                try {
                    parsedMonth = YearMonth.parse(month, formatter);
                    log.info("Parsed month: {}", parsedMonth);
                } catch (DateTimeParseException e) {
                    log.error("Invalid month format received: {}", month);
                    return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.INVALID_MONTH_FORMATE));
                }
            }

            List<Map<String, Object>> creditDetails = creditService.getCreditDetails(customerId, creditReqType, creditId, petrolPumpId,status, parsedMonth);
            log.info("Credit details fetched successfully. Total records: {}", creditDetails.size());

            return ResponseEntity.ok(creditDetails);

        } catch (IllegalArgumentException e) {
            log.error("Bad request: {}", e.getMessage());
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage() != null ? e.getMessage() : "Invalid request parameters."));
        } catch (ResourceNotFoundException e) {
            log.warn("No data found for given criteria.");
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.NO_DATA_FOUND));
        } catch (RuntimeException e) {
            log.error("Unexpected error occurred: ", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, "An unexpected error occurred. Please try again."));
        }
    }

    @PostMapping("/addcreditcustomer")
    public ResponseEntity<?> addCustomerAndVehicles(
            @RequestParam("userId") Integer userId,
            @RequestPart(value = "customerDetail", required = true) String customerDetailInput,
            @RequestPart(value = "identityProofFile", required = false) MultipartFile identityProofFile,
            @RequestPart(value = "blankChequeFile", required = false) MultipartFile blankChequeFile,
            @RequestPart(value = "vehicles") String vehiclesJson) {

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
            String successMessage = "Credit customer " + savedCustomer.getName() + " added successfully.";
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, successMessage));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }catch (DataIntegrityViolationException e) {
            String rootMessage = (e.getRootCause() != null) ? e.getRootCause().getMessage() : "";

            String userMessage;
            if (rootMessage.contains("uk_oh5nd82pf3lh0synvtqcoo4kr")) {
                userMessage = "Company name already exists";
            } else {
                userMessage = "Data integrity violation occurred";
            }

            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, userMessage));
        }


        catch (Exception e) {
            log.error("Error adding customer and vehicles", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }


    @GetMapping("/approved")
    public ResponseEntity<List<ApprovedMonthResponse>> getApprovedRequests(@RequestParam(required = false) Integer petrolPumpId) {
        List<ApprovedMonthResponse> approvedRequests = creditService.getApprovedRequests(petrolPumpId);
        return ResponseEntity.ok(approvedRequests);
    }

    @CrossOrigin(origins = "*")
    @PostMapping(value = "/complete", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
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
                    customerId, inputList, driverPhotos, receiptPhotos, remarks
            );
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, response));

        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            log.error("Error processing credit request", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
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
                return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.ADVANCE_SALARY_REMARK, advanceSalaryRemarks));
            } else if (creditIds != null && !creditIds.isEmpty() && advanceSalaryId == null) {
                String creditRemarks = creditService.getRejectedRemarkByCreditIds(creditIds, customerId);
                return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.CREDIT_REMARK, creditRemarks));
            } else {
                throw new IllegalArgumentException(EfuelConstants.PROVIDE);
            }
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (IllegalStateException | IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            log.error("Unexpected error while fetching remarks: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.FETCHING_ERROR_OCCURED));
        }
    }




    @GetMapping("/fuelcreditapproveddetails")
    public ResponseEntity<?> getFuelCreditApprovedDetails(
            @RequestParam Integer customerId,
            @RequestParam(required = false) List<Integer> creditIds) {
        try {
            List<CreditCompletedDetailResponse> response = creditService.fetchApprovedFuelCreditDetails(customerId, creditIds);
            return ResponseEntity.ok(response);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, "An unexpected error occurred"));
        }
    }



    @GetMapping("/nonfuelcreditapproveddetails")
    public ResponseEntity<?> getNonFuelCreditApprovedDetails(@RequestParam Integer customerId,
                                                             @RequestParam(required = false) List<Integer> creditIds) {
        try {
            List<CreditCompleteResponseNonFuel> response = creditService.fetchApprovedNonFuelCreditDetails(customerId, creditIds);
            return ResponseEntity.ok(response);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, "An unexpected error occurred"));
        }
    }



    @GetMapping("/getcreditdetailsafterapprove")
    public ResponseEntity<?> getCreditDetailsAfterApprove(
            @RequestParam(required = false) Integer userId,
            @RequestParam(required = false) Integer customerId,
            @RequestParam(required = false) String creditReqType,
            @RequestParam(required = false) String approvedDate
    ) {
        try {

            if (creditReqType == null || creditReqType.trim().isEmpty() ||
                    approvedDate == null || approvedDate.trim().isEmpty()) {
                return ResponseEntity.badRequest()
                        .body(Collections.singletonMap(EfuelConstants.ERROR,
                                "Missing required parameters: creditReqType, approvedDate."));
            }
            String finalApprovedDate = Optional.ofNullable(approvedDate)
                    .map(String::trim)
                    .filter(date -> !date.isEmpty())
                    .orElse(null);

            List<Map<String, Object>> creditDetails =
                    creditService.getCreditDetailsAfterApproveByUserOrCustomer(
                            userId, customerId, creditReqType, finalApprovedDate
                    );
            System.err.println(creditDetails);
            if (creditDetails.isEmpty()) {
                throw new RuntimeException("Approved credit details not found for the given criteria.");
            }
            return ResponseEntity.ok(creditDetails);

        } catch (IllegalArgumentException e) {
            e.printStackTrace();
            return ResponseEntity.badRequest()
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));

        } catch (RuntimeException e) {
            e.printStackTrace();  // print full stack trace in console
            String cleanMessage = Optional.ofNullable(e.getMessage())
                    .map(msg -> msg.contains("(Service:") ? msg.substring(0, msg.indexOf("(Service:")).trim() : msg)
                    .orElse("Unknown error");
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, cleanMessage));

        } catch (Exception e) {
            e.printStackTrace();  // print full stack trace in console
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, "An unexpected error occurred"));
        }
    }



    @PutMapping("/updatecreditsforfuel")
    public ResponseEntity<?> updateCreditsByCustomer(
            @RequestParam("customerId") Integer customerId,
            @RequestBody List<FuelTypeCreditInput> creditUpdateInputs) {
        try {
            creditService.updateCreditsByCustomer(customerId, creditUpdateInputs);
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, EfuelConstants.CREDIT_UPDATED));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, "Error updating credit details."));
        }
    }


    @PutMapping("/updatecreditsfornonfuel")
    public ResponseEntity<?> updateCreditsByCustomerForNonFuel(
            @RequestParam("customerId") Integer customerId,
            @RequestBody List<NonFuelTypeInput> creditUpdateInputs) {
        try {
            creditService.updateCreditsByCustomerForNonFuel(customerId, creditUpdateInputs);
            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, EfuelConstants.CREDIT_UPDATED));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, "Error updating credit details."));
        }
    }

    @PostMapping("/advancesalary")
    public ResponseEntity<Map<String, String>> createAdvanceSalary(@RequestBody AdvanceSalaryInput advanceSalaryInput) {
        try {
            creditService.CreateAdvanceSalary(advanceSalaryInput);
            Map<String, String> response = new HashMap<>();
            response.put(EfuelConstants.MESSAGE, EfuelConstants.ADVANCE_SALARY_CREATED);
            return ResponseEntity.ok(response);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (IllegalStateException | IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, "An unexpected error occurred"));
        }
    }


    @GetMapping("/creditsalary")
    public ResponseEntity<List<Map<String, Object>>> getCreditsAndAdvanceSalary(@RequestParam Integer petrolPumpId) {
        List<Map<String, Object>> response = creditService.getCreditsAndAdvanceSalary(petrolPumpId);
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
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }

    @DeleteMapping("/deleteadvancesalary")
    public ResponseEntity<?> deleteAdvanceSalary(@RequestParam Integer advanceSalaryId) {
        try {
            creditService.deleteAdvanceSalary(advanceSalaryId);
            Map<String, String> response = new HashMap<>();
            response.put(EfuelConstants.MESSAGE, EfuelConstants.ADVANCE_SALARY_DELETE);
            return ResponseEntity.ok(response);
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, EfuelConstants.UNEXPECTED_ERORR_OCCURED));
        }
    }



    @PutMapping("/updateadvancesalary")
    public ResponseEntity<?> updateAdvanceSalary( @RequestParam Integer advanceSalaryId ,@RequestBody AdvanceSalaryInput input) {
        try {
            Map<String, Object> response = creditService.updateAdvanceSalary(advanceSalaryId ,input);
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (ResourceNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }

    /**
     * Get the list of all advance salaries
     * Handles empty database, invalid data, and returns custom response fields.
     */

    @GetMapping("/listofadvancesalary")
    public ResponseEntity<?> getAdvanceSalaries(@RequestParam(required = false) Integer userId,
                                                @RequestParam(required = false) Integer petrolPumpId)  {
        try {
            List<AdvanceSalaryResponse> response = creditService.getAdvanceSalaryList(userId, petrolPumpId);
            Map<String, Object> result = new HashMap<>();

            if (CollectionUtils.isNotEmpty(response)) {
                result.put("status", EfuelConstants.STATUS_SUCCESS);
                result.put("message", "Advance salary records fetched successfully.");
                result.put("advance_salary_list", response);
                return ResponseEntity.ok(result);
            }

            result.put("status", EfuelConstants.STATUS_SUCCESS);
            result.put("message", "No advance salary records found.");
            return ResponseEntity.ok(result);

        } catch (Exception e) {
            Map<String, Object> error = new HashMap<>();
            error.put("status", EfuelConstants.ERROR);
            error.put("message", "An error occurred while fetching data.");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
        }
    }


    @GetMapping("/approvedadvancesalaries")
    public ResponseEntity<?> getApprovedAdvanceSalaries(@RequestParam Integer userId,
                                                        @RequestParam Integer petrolPumpId) {
        try {
            List<AdvanceSalaryResponse> response = creditService.getApprovedAdvanceSalaryList(userId, petrolPumpId);
            Map<String, Object> result = new HashMap<>();

            if (CollectionUtils.isNotEmpty(response)) {
                result.put("status", EfuelConstants.STATUS_SUCCESS);
                result.put("message", "Approved advance salaries fetched successfully.");
                result.put("advance_salary_list", response);
                return ResponseEntity.ok(result);
            }

            result.put("status", EfuelConstants.STATUS_SUCCESS);
            result.put("message", "No approved advance salaries found.");
            return ResponseEntity.ok(result);

        } catch (Exception e) {
            Map<String, Object> error = new HashMap<>();
            error.put("status", EfuelConstants.ERROR);
            error.put("message", "An error occurred while fetching approved salaries.");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
        }
    }



    @GetMapping("/products")
    public ResponseEntity<?> getProductsByCategory(
            @RequestParam String category,
            @RequestParam Integer petrolPumpId) {
        try {
            Map<String, String> productDetails = creditService.getProductsByCategory(category, petrolPumpId);
            return ResponseEntity.ok(productDetails);
        } catch (RuntimeException e) {
            return ResponseEntity.badRequest().body(Collections.singletonMap(EfuelConstants.ERROR, e.getMessage()));
        }
    }



    @GetMapping("/getcredits")
    public ResponseEntity<?> getCreditForSaleCalculation(@RequestParam String date, @RequestParam Integer petrolPumpId) {
        try {
            Map<String, Object> response = creditService.getCreditForSaleCalculation(date, petrolPumpId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @PutMapping("/editcreditcustomer")
    public ResponseEntity<?> editCreditCustomer(@RequestPart String customerDetail, @RequestPart(required = false) MultipartFile identityProofFile, @RequestPart(required = false) MultipartFile blankChequeFile){
        try {
            Map<String, Object> response = creditService.editCreditCustomer(customerDetail, identityProofFile, blankChequeFile);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CUSTOMER_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/getgivencredit")
    public ResponseEntity<?> getGivenCredit(@RequestParam Integer customerId){
        try {
            Map<String, Object> response = creditService.getGivenCredit(customerId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/creditexcel")
    public ResponseEntity<?> downloadFuelAndNonFuelCreditExcel(
            @RequestParam Integer petrolPumpId,
            @RequestParam String startDate,
            @RequestParam String endDate) {

        try {
            byte[] excelBytes = creditService.generateFuelAndNonFuelCreditExcel(petrolPumpId, startDate, endDate);

            String fileName = "Fuel_NonFuel_Credit_Report_" + startDate + "_to_" + endDate + ".xlsx";

            ByteArrayResource resource = new ByteArrayResource(excelBytes);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
            headers.set(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + fileName + "\"");

            return ResponseEntity
                    .ok()
                    .headers(headers)
                    .contentLength(excelBytes.length)
                    .body(resource);
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_CREDIT_DATA_FOUND_FOR_THE_GIVEN_DATE_RANGE)){
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

}
