package com.efuel.service;

import com.efuel.input.CompetitorInput;
import com.efuel.input.FuelPurchaseVolumeInput;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public interface CompetitorService {


    Map<String, Object> addCompetitor(CompetitorInput competitorInput);

    Map<String, Object> getAllCompetitor(Integer petrolPumpId);

    Map<String, Object> getPerformance(Integer PetrolPumpId, String primaryCompetitorName, String secondaryCompetitorName);

    Map<String, Object> getCompetitorFuelPurchaseVolume(Integer petrolPumpId, String competitorName, String month);

    Map<String, Object> removeCompetitor(List<String> competitorNames);

    Map<String, Object> editCompetitor(List<FuelPurchaseVolumeInput> fuelPurchaseVolumeInputs);
}
