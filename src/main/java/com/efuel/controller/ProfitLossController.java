package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ProfitLossInput;
import com.efuel.service.ProfitAndLossService;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.InputStreamResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.io.ByteArrayInputStream;
import java.util.Collections;
import java.util.Map;

@RestController
@RequestMapping("efuel/profitloss")
@RequiredArgsConstructor
public class ProfitLossController {

    private final ProfitAndLossService profitAndLossService;

    @GetMapping("/getprofitlossrequireddata")
    public ResponseEntity<?> getDataForProfitLoss(@RequestParam Integer petrolPumpId, @RequestParam String monthYear) {
        try {
            Map<String, Object> response = profitAndLossService.getRequiredDataForProfitLoss(petrolPumpId,monthYear);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    @PostMapping("/submitprofitandloss")
    public ResponseEntity<?> submitProfitAndLoss(@RequestBody ProfitLossInput profitLossInput){
        try {
            Map<String, Object> response = profitAndLossService.createProfitAndLoss(profitLossInput);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.YOU_ALREADY_ADDED_PROFIT_AND_LOSS_ANALYSIS_FOR_THIS_MONTH_AND_YEAR)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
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
    public ResponseEntity<?> getProfitLossDetails(@RequestParam Integer petrolPumpId, @RequestParam String monthYear) {
        try {
            Map<String, Object> response = profitAndLossService.getProfitAndLossDetails(petrolPumpId, monthYear);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PutMapping("/updateprofitandloss")
    public ResponseEntity<?> updateProfitAndLoss(@RequestBody ProfitLossInput profitLossInput){
        try {
            Map<String, Object> response = profitAndLossService.editProfitAndLoss(profitLossInput);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/downloadexcel")
    public ResponseEntity<?> exportProfitLossExcel(
            @RequestParam String startMonthYear,
            @RequestParam String endMonthYear,
            @RequestParam Integer petrolPumpId) {

        try {
            ByteArrayInputStream in = profitAndLossService.generateProfitLossExcel(startMonthYear, endMonthYear, petrolPumpId);
            InputStreamResource file = new InputStreamResource(in);

            return ResponseEntity.ok()
                    .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=profit_loss_report.xlsx")
                    .contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                    .body(file);
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_PROFIT_LOSS_AVAILABLE_FOR_THIS_SELECTED_MONTH_RANGE)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

}
