package com.efuel.service;

import com.efuel.input.ProfitLossInput;
import org.springframework.stereotype.Service;

import java.io.ByteArrayInputStream;
import java.util.Map;

@Service
public interface ProfitAndLossService {

    Map<String, Object> getRequiredDataForProfitLoss(Integer petrolPumpId, String monthYear);

    Map<String, Object> createProfitAndLoss(ProfitLossInput profitLossInput);

    Map<String, Object> getAvailableLastSixMonths(Integer petrolPumpId);

    Map<String, Object> getProfitAndLossDetails(Integer petrolPumpId, String monthYear);

    Map<String, Object> editProfitAndLoss(ProfitLossInput profitLossInput);

    public ByteArrayInputStream generateProfitLossExcel(String startMonthYear, String endMonthYear, Integer petrolPumpId);
//
//    byte [] generateExcelForProfitAndLoss(Integer petrolPumpId, String startDate, String endDate) throws IOException;
}
