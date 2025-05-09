package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ProfitAndLossInput;
import com.efuel.model.ProfitLoss;
import com.efuel.repository.ProfitLossRepository;
import com.efuel.response.ProfitAndLossResponse;
import com.efuel.service.ProfitAndLossService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

@Slf4j
@Service
@RequiredArgsConstructor
public class ProfitAndLossServiceImpl implements ProfitAndLossService {

    private final ProfitLossRepository profitLossRepository;

    @Override
    public Map<String, Object> createProfitAndLoss(List<ProfitAndLossInput> profitAndLossInputs) {
        try {
            if (CollectionUtils.isNotEmpty(profitAndLossInputs)){
                List<ProfitLoss> profitLosses = new ArrayList<>();
                for (ProfitAndLossInput input : profitAndLossInputs){
                    ProfitLoss profitLoss = ProfitLoss.builder()
                            .salesVolume(input.getSalesVolume())
                            .stockVolume(input.getStockVolume())
                            .salesMargin(input.getSalesMargin())
                            .dealerMargin(input.getDealerMargin())
                            .expense(input.getExpense())
                            .profitAndLoss(input.getProfitAndLoss())
                            .fuelType(input.getFuelType())
                            .monthYear(input.getMonthYear())
                            .submitDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
                            .petrolPumpId(input.getPetrolPumpId())
                            .build();
                    profitLosses.add(profitLoss);
                }
                profitLossRepository.saveAll(profitLosses);
                return Map.of(EfuelConstants.MESSAGE, "Profit and Loss analysis data submitted successfully",EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }else {
                return Map.of(EfuelConstants.MESSAGE, "Please give profit and loss details to add", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
        }catch (Exception e){
            log.error("Error on creating profit and loss {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAvailableLastSixMonths(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            // Generate last 6 months from today in "MMMM-yyyy" format
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy", Locale.ENGLISH);
            List<String> lastSixMonths = IntStream.rangeClosed(0, 5)
                    .mapToObj(i -> YearMonth.now().minusMonths(i).format(formatter))
                    .collect(Collectors.toList());

            // Fetch only available months in DB
            List<String> existingMonths = profitLossRepository.findExistingMonthYears(petrolPumpId, lastSixMonths);
            if (CollectionUtils.isNotEmpty(existingMonths)){
                return Map.of(EfuelConstants.MESSAGE, "Available months from last 6 months", "availableMonths", existingMonths, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }else {
                return Map.of(EfuelConstants.MESSAGE, "No months available", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }

        } catch (Exception e) {
            log.error("Error on getting dates: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getProfitAndLossDetails(String monthYear) {
        try {
            if (monthYear == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<ProfitAndLossResponse> responses = profitLossRepository.findByMonthYear(monthYear);
            if (CollectionUtils.isNotEmpty(responses)){
                return Map.of(EfuelConstants.MESSAGE,"Profit loss details", "profit_loss", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE,"No profit loss details found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting profit and loss details : {}", e.getMessage());
            throw e;
        }
    }

}
