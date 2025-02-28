package com.efuel.controller;

import com.efuel.input.FuelTypeCreditInput;
import com.efuel.input.NonFuelTypeInput;
import com.efuel.service.CreditService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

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
    public ResponseEntity<?> initiateCreditForFuel(@RequestBody FuelTypeCreditInput request) {
        try {
            String message = creditService.initiateCreditForFuel(request);
            return ResponseEntity.ok(Collections.singletonMap("message", message));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Error initiating credit: " + e.getMessage());
        }
    }


    @PostMapping("/NonFuelCredit")
    public ResponseEntity<?> initiateCreditForNonFuel(@RequestBody NonFuelTypeInput request) {
        try {
            String credits = creditService.initiateCreditForNonFuel(request);
            return ResponseEntity.ok(Collections.singletonMap("message", credits));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Error initiating credit: " + e.getMessage());
        }
    }

}
