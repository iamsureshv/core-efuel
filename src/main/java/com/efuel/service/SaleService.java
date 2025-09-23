package com.efuel.service;

import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
@Service
public interface SaleService {

    Map<String, Object> getYesterDaySale(Integer petrolPumpId, String createdDate, String fuelType);

    Map<String, Object> getAllSaleMonthYearWithDates(Integer petrolPumpId);

    public Map<String, Object> getFuelRevenueAndVolumeStatus(Integer petrolPumpId);

    Map<String, List<Map<String, Object>>>  getLastSixMonthsSaleDates(Integer petrolPumpId);
}
