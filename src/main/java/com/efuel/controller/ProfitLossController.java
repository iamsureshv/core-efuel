package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ProfitAndLossInput;
import com.efuel.input.ProfitLossInput;
import com.efuel.service.ProfitAndLossService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.util.Collections;
import java.util.List;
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


    //TODO
//
//    @GetMapping("/getprofitlossdetails")
//    public ResponseEntity<?> getProfitLossDetails(@RequestParam String monthYear) {
//        try {
//            Map<String, Object> response = profitAndLossService.getProfitAndLossDetails(monthYear);
//            return ResponseEntity.ok(response);
//        } catch (RuntimeException e) {
//            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
//                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
//            } else {
//                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
//            }
//        }
//
//    }
//
//    @GetMapping("/getReport")
//    public ResponseEntity<ByteArrayResource> getReport(@RequestParam Integer petrolPumpId, @RequestParam String startDate, @RequestParam String endDate) throws IOException {
//        try {
//
//            byte [] generateExcel = profitAndLossService.generateExcelForProfitAndLoss(petrolPumpId, startDate, endDate);
//            ByteArrayResource resource = new ByteArrayResource(generateExcel);
//
//            HttpHeaders headers = new HttpHeaders();
//            headers.add(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=profitansloss_details.xlsx");
//
//            return ResponseEntity.ok()
//                    .headers(headers)
//                    .contentType(MediaType.MULTIPART_FORM_DATA)
//                    .body(resource);
//        }catch (RuntimeException e){
//            throw new RuntimeException(e);
//        }
//    }
//
//    @PutMapping("/updatetprofitandloss")
//    public ResponseEntity<?> updateProfitAndLoss(@RequestBody List<ProfitAndLossInput> inputs){
//        try {
//            Map<String, Object> response = profitAndLossService.editProfitAndLoss(inputs);
//            return ResponseEntity.ok(response);
//        } catch (RuntimeException e) {
//            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
//        }
//    }

}
