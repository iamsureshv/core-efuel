package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ProfitAndLossInput;
import com.efuel.service.ProfitAndLossService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("efuel/profitloss")
@RequiredArgsConstructor
public class ProfitLossController {

    private final ProfitAndLossService profitAndLossService;

    @PostMapping("/submitprofitandloss")
    public ResponseEntity<?> submitProfitAndLoss(@RequestBody List<ProfitAndLossInput> inputs){
        try {
            Map<String, Object> response = profitAndLossService.createProfitAndLoss(inputs);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        }
    }

    @GetMapping("/getprofitlossmonthyear")
    public ResponseEntity<?> getProfitLossMonthDetails(@RequestParam Integer petrolPumpId) {
        try {
            Map<String, Object> response = profitAndLossService.getAvailableLastSixMonths(petrolPumpId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/getprofitlossdetails")
    public ResponseEntity<?> getProfitLossDetails(@RequestParam String monthYear) {
        try {
            Map<String, Object> response = profitAndLossService.getProfitAndLossDetails(monthYear);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }

    }

}
