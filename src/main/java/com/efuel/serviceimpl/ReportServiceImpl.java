package com.efuel.serviceimpl;

import com.efuel.model.FuelStock;
import com.efuel.model.FuelStockLog;
import com.efuel.model.SalesCalculation;
import com.efuel.repository.FuelStockLogRepository;
import com.efuel.repository.SalesCalculationRepository;
import com.efuel.response.StockReportResponse;
import com.efuel.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportServiceImpl implements ReportService {

    private final FuelStockLogRepository fuelStockLogRepository;
    private  final SalesCalculationRepository salesCalculationRepository;
    @Override
    public List<String> getMonthList() {
        return Arrays.stream(Month.values())
                .map(month -> capitalizeFirstLetter(month.name().toLowerCase()))
                .collect(Collectors.toList());
    }

    @Override
    public List<StockReportResponse> getStockReport(LocalDate fromDate, LocalDate toDate) {
        DateTimeFormatter dateTimeFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

        List<FuelStockLog> allLogs = fuelStockLogRepository.findAll();
        List<SalesCalculation> salesCalculations = salesCalculationRepository.findAll(); // FIX: Fetch sales data

        Map<String, StockReportResponse> groupedByFuelType = new HashMap<>();

        allLogs.stream()
                .filter(log -> {
                    try {
                        LocalDateTime createdDateTime = LocalDateTime.parse(log.getCreatedTime(), dateTimeFormatter);
                        LocalDate createdDate = createdDateTime.toLocalDate();
                        return !createdDate.isBefore(fromDate) && !createdDate.isAfter(toDate);
                    } catch (Exception e) {
                        return false;
                    }
                })
                .forEach(log -> {
                    String fuelType = log.getFuelStock() != null ? log.getFuelStock().getFuelType() : "Unknown";

                    StockReportResponse response = groupedByFuelType.getOrDefault(fuelType, new StockReportResponse());

                    double openingStock = log.getOpeningStock() != null ? log.getOpeningStock() : 0.0;
                    double receipt = log.getReceipt() != null ? log.getReceipt() : 0.0;
                    double total = openingStock + receipt;

                    double saleStock = salesCalculations.stream()
                            .filter(s -> s.getTankNumber() != null && s.getTankNumber().equals(log.getTankNumber()))
                            .map(s -> s.getCumulativeSales() != null ? s.getCumulativeSales() : 0.0)
                            .findFirst()
                            .orElse(0.0);

                    double balance = total - saleStock;

                    if (response.getOpeningStock() == null) response.setOpeningStock(0.0);
                    if (response.getReceipt() == null) response.setReceipt(0.0);
                    if (response.getSaleStock() == null) response.setSaleStock(0.0);
                    if (response.getTotal() == null) response.setTotal(0.0);
                    if (response.getBalance() == null) response.setBalance(0.0);

                    response.setFuelType(fuelType);
                    response.setOpeningStock(response.getOpeningStock() + openingStock);
                    response.setReceipt(response.getReceipt() + receipt);
                    response.setSaleStock(response.getSaleStock() + saleStock);
                    response.setTotal(response.getTotal() + total);
                        response.setBalance(response.getBalance() + balance);

                    groupedByFuelType.put(fuelType, response);
                });

        List<String> fuelTypesToMultiply = Arrays.asList("MS", "HSD", "XP 95", "XG");
        fuelTypesToMultiply.forEach(fuelType -> {
            if (groupedByFuelType.containsKey(fuelType)) {
                StockReportResponse response = groupedByFuelType.get(fuelType);
                response.setOpeningStock(response.getOpeningStock() * 15);
                response.setReceipt(response.getReceipt() * 15);
                response.setTotal(response.getTotal() * 15);
                response.setSaleStock(response.getSaleStock() * 15);
                response.setBalance(response.getBalance() * 15);
            }
        });

        return new ArrayList<>(groupedByFuelType.values());
    }



    private String capitalizeFirstLetter(String input) {
        return input.substring(0, 1).toUpperCase() + input.substring(1);
    }
}
