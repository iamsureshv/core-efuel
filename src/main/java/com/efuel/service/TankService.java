package com.efuel.service;

import org.springframework.stereotype.Service;

import java.util.Map;

@Service
public interface TankService {

    Map<String, Object> getAllTankByFuelType(Integer petrolPumpId, String fuelType);

    Map<String, Object> getAllTanksAndFuelTypes(Integer petrolPumpId);
}
