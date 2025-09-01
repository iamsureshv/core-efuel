package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.CSOReportInput;
import com.efuel.model.CSOReport;
import com.efuel.response.CSOReportResponse;
import com.efuel.response.ReportMonthSerialResponse;
import com.efuel.response.StockReportResponse;
import com.efuel.service.ReportService;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.time.LocalDate;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("/efuel/report")
public class ReportController {
    private  final ReportService reportService;

    @GetMapping("/reportmonths")
    public ResponseEntity<List<Map<String, Object>>> getMonthList(@RequestParam Integer petrolPumpId) {
        List<Map<String, Object>> months = reportService.getMonthList(petrolPumpId);
        return ResponseEntity.ok(months);
    }



    @GetMapping("/getstockreport")
    public ResponseEntity<?> getStockReport(
            @RequestParam("fromDate") @DateTimeFormat(pattern = "dd/MM/yyyy") String fromDate,
            @RequestParam("toDate") @DateTimeFormat(pattern = "dd/MM/yyyy") String toDate,
            @RequestParam Integer petrolPumpId) {

        Map<String, Object> report = reportService.getStockReport(fromDate, toDate,petrolPumpId);
        return ResponseEntity.ok(report);
    }

    @PostMapping("/createcsoreport")
    public ResponseEntity<?> createReport(@RequestBody CSOReportInput requestInput) {
        String resultMessage = reportService.createReport(requestInput);

        if ("CSO report created successfully".equals(resultMessage)) {
            return ResponseEntity.ok(Map.of("message", resultMessage));
        } else {
            return ResponseEntity.badRequest().body(Map.of("message", resultMessage));
        }
    }

    @GetMapping("/getcsoreport")
    public ResponseEntity<?> getCsoReportByPumpAndSerialNo(
            @RequestParam Integer petrolPumpId,
            @RequestParam String serialNo) {

        CSOReportResponse response = reportService.getCsoReportByPumpAndSerialNo(petrolPumpId, serialNo);
        if (response == null) {
            return ResponseEntity.badRequest().body(Map.of("message", "No CSO report found for given petrol pump ID and serial number"));
        }
        return ResponseEntity.ok(response);
    }

    @PutMapping("/updatecsoreport")
    public ResponseEntity<?> updateCsoReport( @RequestParam String  serialNo,@RequestBody CSOReportInput requestInput) {
        String resultMessage = reportService.updateCsoReport(serialNo,requestInput);

        if ("CSO report updated successfully".equals(resultMessage)) {
            return ResponseEntity.ok(Map.of("message", resultMessage));
        } else {
            return ResponseEntity.badRequest().body(Map.of("message", resultMessage));
        }
    }


    @GetMapping("/generategstreport")
    public ResponseEntity<?> generateExcelReport(
            @RequestParam Integer petrolPumpId,
            @RequestParam String startDate,
            @RequestParam String endDate,
            HttpServletResponse response) throws IOException {
        boolean hasData = reportService.generateGSTExcelReport(petrolPumpId, startDate, endDate, response);

        if (!hasData) {
            return ResponseEntity
                    .status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, "No data found for the given date range."));
        }

        return ResponseEntity.ok().build();
    }
}
