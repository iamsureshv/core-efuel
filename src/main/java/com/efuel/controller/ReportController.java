package com.efuel.controller;

import com.efuel.response.StockReportResponse;
import com.efuel.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequiredArgsConstructor
@RequestMapping("/efuel")
public class ReportController {
    private  final ReportService reportService;
    @GetMapping("/reportmonths")
    public ResponseEntity<List<String>> getMonthList() {
        List<String> months = reportService.getMonthList();
        return ResponseEntity.ok(months);
    }

    @GetMapping("/getstockreport")
    public ResponseEntity<List<StockReportResponse>> getStockReport(
            @RequestParam("fromDate") @DateTimeFormat(pattern = "dd/MM/yyyy") LocalDate fromDate,
            @RequestParam("toDate") @DateTimeFormat(pattern = "dd/MM/yyyy") LocalDate toDate) {

        List<StockReportResponse> report = reportService.getStockReport(fromDate, toDate);
        return ResponseEntity.ok(report);
    }




}
