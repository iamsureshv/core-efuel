package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.DailySaleRegisterInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.SaleDateWithUserResponse;
import com.efuel.response.SalesData;
import com.efuel.service.SaleService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@RequiredArgsConstructor
@Service
public class SaleServiceImpl implements SaleService {

    private final UploadImageHelper uploadImageHelper;
    private final FuelSaleRepository fuelSaleRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;
    private final TankRepository tankRepository;
    private final DipRepository dipRepository;
    private final FuelStockRepository fuelStockRepository;
    private final SaleRepository saleRepository;
    private final SaleCalculationRepository saleCalculationRepository;


    @Override
    public Map<String, Object> getYesterDaySale(Integer petrolPumpId, String saleDate, String fuelType) {
        try {
            if (petrolPumpId == null || saleDate == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<Object[]> rawResults = saleRepository.findByPetrolPumpIdAndCreatedDate(petrolPumpId, saleDate, fuelType);

            List<SalesData> salesData = rawResults.stream().map(row -> {
                SalesData data = new SalesData();
                data.setTankNumber((Integer) row[0]);
                data.setTestingQuantity((Integer) row[1]);
                data.setTodaysSales(row[2] != null ? ((Number) row[2]).doubleValue() : null);
                data.setCumulativeSales(row[3] != null ? ((Number) row[3]).doubleValue() : null);
                data.setYesterdaysSales(row[4] != null ? ((Number) row[4]).doubleValue() : null);
                return data;
            }).toList();

            if (!salesData.isEmpty()) {
                return Map.of(
                        EfuelConstants.MESSAGE, "Yesterday sales details",
                        "sale", salesData,
                        EfuelConstants.STATUS, EfuelConstants.SUCCESS
                );
            }

            throw new RuntimeException("Sales not found");
        } catch (Exception e) {
            log.error("Error in getting yesterday sales: {}", e.getMessage());
            throw e;
        }
    }


    @Override
    public Map<String, Object> getAllSaleMonthYearWithDates(Integer petrolPumpId) {
        try {
            Set<SaleDateWithUserResponse> dates = saleRepository.getAllFuelSoldDatesWithUserName(petrolPumpId);

            DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

            List<SaleDateWithUserResponse> sortedDates = dates.stream()
                    .filter(dto -> dto.getFullName() != null && !dto.getFullName().isBlank())
                    .sorted(Comparator.comparing(dto -> LocalDate.parse(dto.getSaleDate(), inputFormatter)))
                    .toList();

            String monthYear = "";
            if (!sortedDates.isEmpty()) {
                LocalDate referenceDate = LocalDate.parse(sortedDates.get(0).getSaleDate(), inputFormatter);
                monthYear = referenceDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH)
                        + " - " + referenceDate.getYear();
            }

            // Create a list of date entries
            List<Map<String, String>> dateList = new ArrayList<>();
            for (SaleDateWithUserResponse dto : sortedDates) {
                Map<String, String> dateEntry = new LinkedHashMap<>();
                LocalDate parsedDate = LocalDate.parse(dto.getSaleDate(), inputFormatter);
                dateEntry.put("date", parsedDate.format(inputFormatter)); // only date part
                dateEntry.put("fullName", dto.getFullName());
                dateList.add(dateEntry);
            }

            // Prepare response with the total sales included
            Map<String, Object> monthBlock = new LinkedHashMap<>();
            monthBlock.put("month", monthYear);
            monthBlock.put("date_list", dateList);

            Map<String, Object> response = new LinkedHashMap<>();
            response.put("all_date_with_month", monthBlock);

            return response;
        } catch (Exception e) {
            log.error("Error on getting sale month and date list: {}", e.getMessage(), e);
            throw e;
        }
    }


//    @Override
//    public Map<String, Object> getFuelRevenueAndVolumeStatus(Integer petrolPumpId) {
//        try {
//            if (petrolPumpId == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            LocalDateTime now = LocalDateTime.now();
//            LocalDateTime startOfToday = now.toLocalDate().atStartOfDay();
//            LocalDateTime startOfWeek = now.with(DayOfWeek.MONDAY).toLocalDate().atStartOfDay();
//            LocalDateTime startOfMonth = now.withDayOfMonth(1).toLocalDate().atStartOfDay();
//
////            System.err.println("Today:"+startOfToday);
////            System.err.println("This week:"+startOfWeek);
////            System.err.println("This month:"+startOfMonth);
//
//
//            // Get fuel revenue and volume stats
//            Map<String, Object> todayStats = formatStats(
//                    nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfToday, now));
//            Map<String, Object> weekStats = formatStats(
//                    nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfWeek, now));
//            Map<String, Object> monthStats = formatStats(
//                    nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfMonth, now));
//
//            // Get today's date prefix
//            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//            String todayDatePrefix = now.format(formatter);
//
//            // Fetch opening balance
////            Optional<SaleCalculation> saleCalcOpt = saleCalculationRepository
////                    .findLatestByPetrolPumpIdAndStoredDatePrefix(petrolPumpId, todayDatePrefix);
//
//            SaleCalculation saleCalcOpt = saleCalculationRepository.findLatestSaleCalculationByPetrolPumpId(petrolPumpId);
//            System.err.println(saleCalcOpt);
//            double closingBalance = truncateTo2DecimalPlaces(saleCalcOpt.getClosingBalance() != null ?saleCalcOpt.getClosingBalance() : 0.0);
//
//            // If sales calculation found if storedDate is equal to today date then use its opening balance or else use closing balance
//            double openingBalance = 0.0;
//            if (saleCalcOpt != null && saleCalcOpt.getStoredDate() != null) {
//                String storedDate = saleCalcOpt.getStoredDate();
//                if (storedDate.contains(todayDatePrefix)) {
//                    openingBalance = truncateTo2DecimalPlaces(saleCalcOpt.getOpeningBalance() != null ? saleCalcOpt.getOpeningBalance() : 0.0);
//                } else {
//                    openingBalance = closingBalance;
//                }
//            } else {
//                openingBalance = closingBalance;
//            }
//
//
//            // Prepare response
//            Map<String, Object> revenueData = new HashMap<>();
//            revenueData.put("todayOpeningBalance", openingBalance);
//            revenueData.put("today", todayStats);
//            revenueData.put("week", weekStats);
//            revenueData.put("month", monthStats);
//
//            return Map.of(
//                    EfuelConstants.MESSAGE, "Fuel revenue details",
//                    "revenue", revenueData,
//                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
//            );
//        } catch (Exception e) {
//            log.error("Error on getting fuel revenue details: {}", e.getMessage());
//            throw e;
//        }
//    }


    @Override
    public Map<String, Object> getFuelRevenueAndVolumeStatus(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            LocalDateTime now = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
            LocalDateTime startOfToday = now.toLocalDate().atStartOfDay();
            LocalDateTime startOfWeek = now.with(DayOfWeek.MONDAY).toLocalDate().atStartOfDay();
            LocalDateTime startOfMonth = now.withDayOfMonth(1).toLocalDate().atStartOfDay();

            // Get fuel revenue and volume stats
            Map<String, Object> todayStats = formatStats(
                    nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfToday, now));
            Map<String, Object> weekStats = formatStats(
                    nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfWeek, now));
            Map<String, Object> monthStats = formatStats(
                    nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfMonth, now));

            // Get today's date prefix
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            String todayDatePrefix = now.format(formatter);

            // Fetch latest sale calculation
            SaleCalculation saleCalcOpt = saleCalculationRepository.findLatestSaleCalculationByPetrolPumpId(petrolPumpId);
            double closingBalance = 0.0;
            double openingBalance = 0.0;

            if (saleCalcOpt != null) {
                closingBalance = truncateTo2DecimalPlaces(
                        saleCalcOpt.getClosingBalance() != null ? saleCalcOpt.getClosingBalance() : 0.0);

                if (saleCalcOpt.getStoredDate() != null && saleCalcOpt.getStoredDate().contains(todayDatePrefix)) {
                    openingBalance = truncateTo2DecimalPlaces(
                            saleCalcOpt.getOpeningBalance() != null ? saleCalcOpt.getOpeningBalance() : 0.0);
                } else {
                    openingBalance = closingBalance;
                }
            } else {
                log.warn("No SaleCalculation found for petrolPumpId: {}", petrolPumpId);
                // openingBalance and closingBalance will remain 0.0
            }

            // Prepare response
            Map<String, Object> revenueData = new HashMap<>();
            revenueData.put("todayOpeningBalance", openingBalance);
            revenueData.put("today", todayStats);
            revenueData.put("week", weekStats);
            revenueData.put("month", monthStats);

            return Map.of(
                    EfuelConstants.MESSAGE, "Fuel revenue details",
                    "revenue", revenueData,
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );
        } catch (Exception e) {
            log.error("Error on getting fuel revenue details: {}", e.getMessage(), e);
            throw e;
        }
    }




    private double truncateTo2DecimalPlaces(double value) {
        return BigDecimal.valueOf(value)
                .setScale(2, RoundingMode.DOWN)
                .doubleValue();
    }

    private Map<String, Object> formatStats(Map<String, Object> stats) {
        Map<String, Object> formatted = new HashMap<>();
        for (Map.Entry<String, Object> entry : stats.entrySet()) {
            Object value = entry.getValue();
            if (value instanceof Number) {
                double val = ((Number) value).doubleValue();
                formatted.put(entry.getKey(), truncateTo2DecimalPlaces(val));
            } else {
                formatted.put(entry.getKey(), value);
            }
        }
        return formatted;
    }





}
