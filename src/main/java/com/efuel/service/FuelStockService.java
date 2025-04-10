package com.efuel.service;

import com.efuel.input.FuelStockInput;
import org.springframework.stereotype.Service;

import java.util.Map;

@Service
public interface FuelStockService {

    Map<String, Object> getFuelStock(Integer petrolPumpId);

    Map<String, Object> getAllNonFuelStock(Integer petrolPumpId);

    Map<String, Object> createFuelStock(FuelStockInput fuelStockInput);

    Map<String, Object> updateFuelStock(FuelStockInput fuelStockInput);

    Map<String, Object> inactiveFuelStock(FuelStockInput fuelStockInput);
}
