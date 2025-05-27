package com.efuel.service;

import com.efuel.input.ProfitLossInput;
import org.springframework.stereotype.Service;
import java.util.Map;

@Service
public interface ProfitAndLossService {

    Map<String, Object> getRequiredDataForProfitLoss(Integer petrolPumpId, String monthYear);

    Map<String, Object> createProfitAndLoss(ProfitLossInput profitLossInput);

    Map<String, Object> getAvailableLastSixMonths(Integer petrolPumpId);

    Map<String, Object> getProfitAndLossDetails(Integer petrolPumpId, String monthYear);
//
//    Map<String, Object> editProfitAndLoss(List<ProfitAndLossInput> profitAndLossInputs);
//
//    byte [] generateExcelForProfitAndLoss(Integer petrolPumpId, String startDate, String endDate) throws IOException;
}
