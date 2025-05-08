package com.efuel.service;

import com.efuel.input.ProfitAndLossInput;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public interface ProfitAndLossService {

    Map<String, Object> createProfitAndLoss(List<ProfitAndLossInput> profitAndLossInputs);

    Map<String, Object> getAvailableLastSixMonths(Integer petrolPumpId);

    Map<String, Object> getProfitAndLossDetails(String monthYear);
}
