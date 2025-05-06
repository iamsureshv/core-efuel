package com.efuel.service;

import com.efuel.response.StockReportResponse;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;

@Service
public interface ReportService {
    List<String> getMonthList();


    List<StockReportResponse> getStockReport(LocalDate fromDate, LocalDate toDate);
}
