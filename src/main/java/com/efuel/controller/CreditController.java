package com.efuel.controller;

import com.efuel.input.CreditApproveInput;
import com.efuel.input.FuelTypeCreditInput;
import com.efuel.input.NonFuelTypeInput;
import com.efuel.model.CreditDetails;
import com.efuel.response.CreditApprovalResponse;
import com.efuel.response.FuelTypeCreditResponse;
import com.efuel.response.NonFuelTypeResponse;
import com.efuel.service.CreditService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.List;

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
    @PostMapping("/FuelCredit")
    public ResponseEntity<?> initiateCreditForFuel(@RequestBody List<FuelTypeCreditInput> requests) {
        try {
            for (FuelTypeCreditInput request : requests) {
                creditService.initiateCreditForFuel(request);
            }
            return ResponseEntity.ok(Collections.singletonMap("message", "Credits initiated successfully"));
        } catch (RuntimeException e) {
            if (e.getMessage().equals("Duplicate vehicle number.")) {
                return ResponseEntity.status(HttpStatus.CONFLICT).body(Collections.singletonMap("error", "Vehicle number already exists."));
            } else if (e.getMessage().equals("Invalid fuel type.") || e.getMessage().equals("Invalid fill type.")) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap("error", e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap("error", "Error credit initiating."));
            }
        }
    }


    @PostMapping("/NonFuelCredit")
    public ResponseEntity<?> initiateCreditForNonFuel(@RequestBody List<NonFuelTypeInput> requests) {
        try {
            for (NonFuelTypeInput request : requests) {
                creditService.initiateCreditForNonFuel(request);
            }
            return ResponseEntity.ok(Collections.singletonMap("message", "Credits initiated successfully."));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Error initiating credit: " + e.getMessage());
        }
    }

    @GetMapping("/getFuelCredit")
    public ResponseEntity<?> getCreditDetailsForFuel(@RequestParam(required = false) Integer userId, @RequestParam(required = false) Integer creditId) {
        if (creditId == null) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body("Error: Credit ID must be provided.");
        }
        try {
            FuelTypeCreditResponse creditDetails = creditService.getCreditDetailsForFuel(userId, creditId);
            return ResponseEntity.ok(creditDetails);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Error fetching credit details: " + e.getMessage());
        }
    }

    @GetMapping("/getNonFuelCredit")
    public ResponseEntity<?> getCreditDetailsForNonFuel(@RequestParam(required = false) Integer userId, @RequestParam(required = false) Integer creditId) {
        try {
            NonFuelTypeResponse creditDetails = creditService.getCreditDetailsForNonFuel(userId, creditId);
            return ResponseEntity.ok(creditDetails);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Error fetching credit details: " + e.getMessage());
        }

    }

    @PutMapping("/creditApprove")
    public ResponseEntity<?> approveCredit(@RequestParam(required = false) Integer customerId,
                                           @RequestParam(required = false) Integer creditId,
                                           @RequestBody List<CreditApproveInput> approvals,
                                           @RequestParam(required = false) String remarks,
                                           @RequestParam boolean approve,
                                           @RequestParam Integer approverId) {
        CreditApprovalResponse response = creditService.approveCredit(customerId, creditId, approvals, remarks, approve, approverId);
        return ResponseEntity.ok(response);
    }


}
