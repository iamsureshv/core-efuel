package com.efuel.service;

import com.efuel.input.ProfitAndLossInput;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Service
public interface ProfitAndLossService {

    Map<String, Object> createProfitAndLoss(List<ProfitAndLossInput> profitAndLossInputs);

    Map<String, Object> getAvailableLastSixMonths(Integer petrolPumpId);

    Map<String, Object> getProfitAndLossDetails(String monthYear);

    byte [] generateExcelForProfitAndLoss(Integer petrolPumpId, String startDate, String endDate) throws IOException;
}
