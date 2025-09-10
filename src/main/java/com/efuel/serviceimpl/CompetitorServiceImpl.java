package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.CompetitorInput;
import com.efuel.input.FuelPurchaseVolumeInput;
import com.efuel.model.Competitor;
import com.efuel.repository.CompetitorRepository;
import com.efuel.response.CompetitorResponse;
import com.efuel.service.CompetitorService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;
import org.springframework.util.ObjectUtils;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Slf4j
@RequiredArgsConstructor
@Service
public class CompetitorServiceImpl implements CompetitorService {

    private final CompetitorRepository competitorRepository;


    @Override
    public Map<String, Object> addCompetitor(CompetitorInput competitorInput) {
        try {
            if (!ObjectUtils.isEmpty(competitorInput)){
                List<Competitor> competitors = new ArrayList<>();
                String date = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10);
                String month = EfuelUtil.getMonthNameFromDate(date);
                List<Competitor> competitorList = new ArrayList<>();
                for (int i =0; i< competitorInput.getFuelPurchaseVolumeInputs().size(); i++){
                    Competitor competitor = Competitor.builder()
                            .competitorName(competitorInput.getCompetitorName())
                            .totalPurchaseVolume(competitorInput.getFuelPurchaseVolumeInputs().get(i).getTotalPurchaseVolume())
                            .fuel(competitorInput.getFuelPurchaseVolumeInputs().get(i).getFuel())
                            .petrolPumpId(competitorInput.getPetrolPumpId())
                            .date(date)
                            .month(competitorInput.getMonth())
                            .build();
                    competitorList.add(competitor);
                }
                competitorRepository.saveAll(competitorList);
                return Map.of(EfuelConstants.MESSAGE, "Competitor analysis data submitted successfully",EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }else {
                return Map.of(EfuelConstants.MESSAGE, "please give competitor details", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
        } catch (Exception e) {
            log.error("Error on adding competitor {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAllCompetitor(Integer petrolPumpId) {
        try {
            if (petrolPumpId  == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<String> competitorName = competitorRepository.
                    findCompetitorNameByPetrolPumpId(petrolPumpId);
            if (CollectionUtils.isNotEmpty(competitorName)){
                return Map.of(EfuelConstants.MESSAGE, "Competitor names", "Competitor_list",competitorName,EfuelConstants.STATUS,EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No competitor names available", EfuelConstants.STATUS,EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting competitor list: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getPerformance(Integer petrolPumpId, String primaryCompetitorName, String secondaryCompetitorName) {
        try {
            if (petrolPumpId == null || primaryCompetitorName == null || secondaryCompetitorName == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            if (primaryCompetitorName.equalsIgnoreCase(secondaryCompetitorName)) {
                throw new RuntimeException("Primary and Secondary competitor names must not be the same.");
            }
            LocalDate endDate = LocalDate.now();
            LocalDate startDate = endDate.minusMonths(6);

            List<CompetitorResponse> competitorResponses = competitorRepository.getMonthlyCompetitorPerformance(
                    petrolPumpId, primaryCompetitorName, secondaryCompetitorName, startDate, endDate
            );
            Map<String, CompetitorResponse> mergedMap = new LinkedHashMap<>();

            for (CompetitorResponse entry : competitorResponses) {
                String key = entry.getFuelType() + "_" + entry.getMonth();
                mergedMap.compute(key, (k, competitorResponse) -> {
                    if (competitorResponse == null) return entry;
                    if (entry.getTotalPurchaseVolumeOfCompetitorOne() != 0)
                        competitorResponse.setTotalPurchaseVolumeOfCompetitorOne(entry.getTotalPurchaseVolumeOfCompetitorOne());
                    if (entry.getTotalPurchaseVolumeOfCompetitorTwo() != 0)
                        competitorResponse.setTotalPurchaseVolumeOfCompetitorTwo(entry.getTotalPurchaseVolumeOfCompetitorTwo());
                    return competitorResponse;
                });
            }

            List<CompetitorResponse> competitorResponse = new ArrayList<>(mergedMap.values());

            return Map.of(EfuelConstants.MESSAGE, "Performance details", "Competitor_performance_list", competitorResponse, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting competitor performance: {}",e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getCompetitorFuelPurchaseVolume(Integer petrolPumpId, String competitorName, String month) {
        try {
            if (petrolPumpId == null || competitorName == null || month == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<Competitor> competitors = competitorRepository.findByPumpAndCompetitorAndMonth(petrolPumpId, competitorName, month);
            if (CollectionUtils.isNotEmpty(competitors)){
                return Map.of(EfuelConstants.MESSAGE, "Competitor fuel purchase volume details", "Competitor_fuel_purchase", competitors, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No competitor fuel purchase volume details available", EfuelConstants.STATUS,EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on editing competitor: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> removeCompetitor(List<String> competitorNames) {
        try {
            if (CollectionUtils.isNotEmpty(competitorNames)){

                List<Competitor> competitors = competitorRepository.findByCompetitorNameIn(competitorNames);
                if (CollectionUtils.isNotEmpty(competitors)){
                    competitorRepository.deleteAll(competitors);
                    return Map.of(EfuelConstants.MESSAGE, "Competitor has been removed successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                }else {
                    return Map.of(EfuelConstants.MESSAGE, "No competitor found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

                }
            }else {
                return Map.of(EfuelConstants.MESSAGE, "Please give at lest one competitor name to remove", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
        } catch (Exception e) {
            log.error("Error on deleting competitor: {}",e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> editCompetitor(List<FuelPurchaseVolumeInput> fuelPurchaseVolumeInputs) {
        try {
            if (CollectionUtils.isNotEmpty(fuelPurchaseVolumeInputs)){

                for (FuelPurchaseVolumeInput input : fuelPurchaseVolumeInputs){
                    Competitor competitor = competitorRepository.findById(input.getId()).orElseThrow(() -> new RuntimeException("Competitor Not found"));
                    competitor.setFuel(input.getFuel());
                    competitor.setTotalPurchaseVolume(input.getTotalPurchaseVolume());
                    competitorRepository.save(competitor);
                }
                return Map.of(EfuelConstants.MESSAGE, "Competitor data updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "Please provide at lest one details to update.", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on updating competitor details: {}", e.getMessage());
            throw e;
        }
    }
}
