package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.FuelTypeCreditInput;
import com.efuel.model.CreditDetails;
import com.efuel.service.CreditService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/efuel")
@RequiredArgsConstructor
@Slf4j
public class CreditController {

    private final CreditService creditService;
    Map<String, String> response = new HashMap<>();

    /*
   In this API  CA has to create the credits for manager/owner and he has to approve.During credit creation he used the
   details of company name, vehicle details and fuel details.
    */
    @PostMapping("/FuelCredit")
    public ResponseEntity<?> initiateCreditForFuel(@RequestBody FuelTypeCreditInput request) {
        try {
            List<CreditDetails> credits = creditService.initiateCreditForFuel(request);
            response.put(EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            response.put(EfuelConstants.MESSAGE, "Credit initiated successfully.");
            response.put("creditDetails", String.valueOf(credits));
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            log.error("Error initiating credit", e);
            response.put(EfuelConstants.STATUS, EfuelConstants.ERROR);
            response.put(EfuelConstants.MESSAGE, "Error initiating credit: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
        }
    }


//    @PostMapping("/FuelCredit")
//    public ResponseEntity<?> initiateCreditForFuel(@RequestBody FuelTypeCreditInput request) {
//        try {
//            List<CreditDetails> credits = creditService.initiateCreditForNonFuel(request);
//            response.put(EfuelConstants.STATUS, EfuelConstants.SUCCESS);
//            response.put(EfuelConstants.MESSAGE, "Credit initiated successfully.");
//            response.put("creditDetails", String.valueOf(credits));
//            return ResponseEntity.ok(response);
//        } catch (Exception e) {
//            log.error("Error initiating credit", e);
//            response.put(EfuelConstants.STATUS, EfuelConstants.ERROR);
//            response.put(EfuelConstants.MESSAGE, "Error initiating credit: " + e.getMessage());
//            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
//        }
//    }

}
