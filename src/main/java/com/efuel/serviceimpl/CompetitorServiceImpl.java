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
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@RequiredArgsConstructor
@Service
public class CompetitorServiceImpl implements CompetitorService {

    private final CompetitorRepository competitorRepository;


    @Override
    public Map<String, Object> addCompetitor(CompetitorInput competitorInput) {
        try {
            if (!ObjectUtils.isEmpty(competitorInput)) {
                List<Competitor> competitors = new ArrayList<>();
                String date = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0, 10);

                // 1. Fetch already existing competitors for this month, pump, and competitor
                List<Competitor> existingRecords = competitorRepository
                        .findByCompetitorNameAndPetrolPumpIdAndMonth(
                                competitorInput.getCompetitorName(),
                                competitorInput.getPetrolPumpId(),
                                competitorInput.getMonth()
                        );

                Set<String> existingFuels = existingRecords.stream()
                        .map(Competitor::getFuel)
                        .collect(Collectors.toSet());

                // 2. Check duplicates inside request
                Set<String> fuelSet = new HashSet<>();
                for (var fuelInput : competitorInput.getFuelPurchaseVolumeInputs()) {
                    if (!fuelSet.add(fuelInput.getFuel())) {
                        return Map.of(
                                EfuelConstants.MESSAGE, "Duplicate fuel type in request: " + fuelInput.getFuel(),
                                EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
                        );
                    }
                }

                // 3. Build new records only if not present already
                List<Competitor> competitorList = new ArrayList<>();
                List<String> skippedFuels = new ArrayList<>();
                List<String> addedFuels = new ArrayList<>();

                for (FuelPurchaseVolumeInput fuelInput : competitorInput.getFuelPurchaseVolumeInputs()) {
                    if (existingFuels.contains(fuelInput.getFuel())) {
                        skippedFuels.add(fuelInput.getFuel());
                        continue; // skip this one
                    }

                    Competitor competitor = Competitor.builder()
                            .competitorName(competitorInput.getCompetitorName())
                            .totalPurchaseVolume(fuelInput.getTotalPurchaseVolume())
                            .fuel(fuelInput.getFuel())
                            .petrolPumpId(competitorInput.getPetrolPumpId())
                            .date(date)
                            .month(competitorInput.getMonth())
                            .build();
                    competitorList.add(competitor);
                    addedFuels.add(fuelInput.getFuel());
                }

                if (!competitorList.isEmpty()) {
                    competitorRepository.saveAll(competitorList);
                }

                StringBuilder message = new StringBuilder();
                if (!addedFuels.isEmpty()) {
                    message.append("Added fuels: ").append(String.join(", ", addedFuels)).append(". ");
                }
                if (!skippedFuels.isEmpty()) {
                    message.append("This fuel types already exist in DB: ").append(String.join(", ", skippedFuels));
                }

                return Map.of(
                        EfuelConstants.MESSAGE, message.toString(),
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            } else {
                return Map.of(
                        EfuelConstants.MESSAGE, "please give competitor details",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
                );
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
                    Competitor competitor;

                    if (input.getId() != null) {
                        // ✅ Update existing
                        competitor = competitorRepository.findById(input.getId())
                                .orElseThrow(() -> new RuntimeException("Competitor not found with ID: " + input.getId()));
                    } else {
                        // ✅ Create new competitor if ID is null
                        competitor = new Competitor();
                        competitor.setPetrolPumpId(input.getPetrolPumpId()); // make sure to set pumpId
                    }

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
