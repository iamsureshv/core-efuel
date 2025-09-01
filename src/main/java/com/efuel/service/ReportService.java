package com.efuel.service;

import com.efuel.input.CSOReportInput;
import com.efuel.response.CSOReportResponse;
import com.efuel.response.ReportMonthSerialResponse;
import com.efuel.response.StockReportResponse;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public interface ReportService {
    List<Map<String, Object>> getMonthList(Integer petrolPumpId);


    Map<String, Object> getStockReport(String fromDate, String toDate, Integer petrolPumpId);

    String createReport(CSOReportInput requestInput);


    CSOReportResponse getCsoReportByPumpAndSerialNo(Integer petrolPumpId, String serialNo);

    String updateCsoReport(String serialNo, CSOReportInput requestInput);

    public boolean generateGSTExcelReport(Integer petrolPumpId, String startDate, String endDate, HttpServletResponse response) throws IOException;
}
