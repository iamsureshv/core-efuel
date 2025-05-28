package com.efuel.service;

import com.efuel.input.FuelPriceInput;
import com.efuel.input.InitialSetUpInput;
import com.efuel.input.PetrolPumpRequest;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@Service
public interface PetrolPumpService {

	Map<String, Object> registerPetrolPump(PetrolPumpRequest request);

	public String uploadPetrolPumpData(MultipartFile file);

    String performInitialSetup(InitialSetUpInput req);

	String checkAndUpdateSubscriptionStatus(Integer petrolPumpId);

	Map<String, Object> updateFuelPrice(FuelPriceInput fuelPriceInput);
}
