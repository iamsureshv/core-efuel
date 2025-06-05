package com.efuel.serviceimpl;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.constants.EfuelConstants;
import com.efuel.model.*;
import com.efuel.model.Nozzle;
import com.efuel.model.PurchaseDetails;
import com.efuel.model.PurchaseFuelType;
import com.efuel.model.PurchaseProduct;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.DashboardService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.TextStyle;
import java.util.*;
import java.util.concurrent.atomic.AtomicReference;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
@Slf4j
@RequiredArgsConstructor
public class DashboardServiceImpl implements DashboardService {

    private final SaleRepository saleRepository;
    private final FuelSaleRepository fuelSaleRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final NozzleRepository nozzleRepository;
    private final FuelDetailsTableRepository fuelDetailsTableRepository;
    private final PaymentRepository paymentRepository;
    private final CreditAmountRepository creditAmountRepository;
    private final PurchaseRepository purchaseRepository;
    private final ProfitLossRepository profitLossRepository;
    private final CreditRepository creditRepository;

    @Override
    public FuelSalesAndPurchaseResponse getFuelSalesAndPurchase(Integer petrolPumpId, String fuelTypeFilter, String monthFilter) {
        String currentDate = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0, 10);

        LocalDateTime sixMonthsAgo = LocalDateTime.now().minusMonths(6);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        String sixMonthsAgoStr = sixMonthsAgo.format(formatter);
        log.info(sixMonthsAgoStr);
        Double totalLitres = purchaseRepository.getTotalFuelPurchaseLitresInLastSixMonths(petrolPumpId, sixMonthsAgo);
        log.info("{}total litres", totalLitres);
        List<Object[]> fuelSales = nozzleReadingRepository.getFuelSalesAmountAndNozzleId(petrolPumpId, sixMonthsAgoStr);
        log.info("{}fuel sales", fuelSales);
        AtomicReference<Double> totalFuelQty = new AtomicReference<>(0.0);
        List<FuelSaleResponse> fuelSaleResponses = fuelSales.stream()
                .map(row -> {
                    Double saleAmount = (Double) row[0];
                    Integer nozzleId = (Integer) row[1];

                    return nozzleRepository.findById(nozzleId)
                            .map(nozzle -> {
                                String fuelType = nozzle.getFuelType();
                                if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) {
                                    return null;
                                }

                                List<String> priceList = fuelDetailsTableRepository.findLatestPriceByFuelType(fuelType, petrolPumpId);
                                String priceStr = (priceList != null && !priceList.isEmpty()) ? priceList.get(0) : null;
                                Double fuelPrice = (priceStr != null) ? Double.parseDouble(priceStr) : null;

                                if (fuelPrice == null || fuelPrice <= 0) return null;

                                double quantity = saleAmount / fuelPrice;
                                totalFuelQty.updateAndGet(v -> v + quantity);

                                return new FuelSaleResponse(fuelType, saleAmount, quantity);
                            })
                            .orElse(null);
                })
                .filter(Objects::nonNull)
                .distinct()
                .toList();

        Double totalSaleKl = roundToThreeDecimalPlaces(totalFuelQty.get() / 1000);

        Double totalPurchaseKl = roundToThreeDecimalPlaces(totalLitres / 1000);

        return new FuelSalesAndPurchaseResponse(
                totalSaleKl,
                totalPurchaseKl,
                prepareMonthlyData(petrolPumpId, fuelTypeFilter, monthFilter),
                prepareDailyTransactions(petrolPumpId, fuelTypeFilter)
        );
    }


    private double roundToThreeDecimalPlaces(double value) {
        return Math.round(value * 1000.0) / 1000.0;
    }

    private List<MonthWiseSalesAndPurchaseResponse> prepareMonthlyData(Integer petrolPumpId, String fuelTypeFilter, String monthFilter) {
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");
        List<Object[]> salesData = nozzleReadingRepository.getMonthWiseSalesGroupedByFuelType(petrolPumpId);
        List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId, "Fuel");

        Map<String, Double> salesMap = salesData.stream()
                .filter(data -> fuelTypeFilter == null || fuelTypeFilter.equalsIgnoreCase((String) data[1]))
                .filter(data -> monthFilter == null || ((String) data[0]).startsWith(monthFilter))
                .collect(Collectors.toMap(
                        data -> data[0] + "|" + data[1],
                        data -> data[2] != null ? ((Double) data[2]) / 1000 : 0.0
                ));

        Map<String, Double> purchaseMap = purchaseData.stream()
                .filter(data -> data.length > 1)
                .filter(data -> fuelTypeFilter == null || fuelTypeFilter.equalsIgnoreCase((String) data[1]))
                .filter(data -> monthFilter == null || ((String) data[0]).startsWith(monthFilter))
                .collect(Collectors.toMap(
                        data -> data[0] + "|" + data[1],
                        data -> (data.length > 2 && data[2] != null && data[2] instanceof Double) ? ((Double) data[2]) / 1000 : 0.0
                ));


        Set<String> keys = new TreeSet<>();
        keys.addAll(salesMap.keySet());
        keys.addAll(purchaseMap.keySet());

        List<MonthWiseSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();

        for (String key : keys) {
            String[] parts = key.split("\\|");
            String monthStr = parts[0];
            String fuelType = parts[1] != null ? parts[1].toUpperCase() : "UNKNOWN";

            YearMonth yearMonth = YearMonth.parse(monthStr, DateTimeFormatter.ofPattern("yyyy-MM"));
            String formattedMonth = yearMonth.format(outputFormatter);

            Double salesKl = salesMap.getOrDefault(key, 0.0);
            Double purchaseKl = purchaseMap.getOrDefault(key, 0.0);

            monthlyResponses.add(new MonthWiseSalesAndPurchaseResponse(
                    formattedMonth,
                    fuelType,
                    salesKl,
                    purchaseKl
            ));
        }
        return monthlyResponses;
    }

    private List<DayWiseSalesAndPurchaseResponse> prepareDailyTransactions(Integer petrolPumpId, String fuelTypeFilter) {
        List<Object[]> salesRecords = nozzleReadingRepository.getAllDailySalesAmountAndNozzleIdWithDate(petrolPumpId);
        log.info("Fetched {} sales records", salesRecords.size());

        List<PurchaseDetails> purchases = purchaseRepository.findAllByPetrolPumpIdAndType(petrolPumpId, "Fuel");
        log.info("Fetched {} purchase records", purchases.size());

        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");

        List<DayWiseSalesAndPurchaseResponse> allTransactions = new ArrayList<>();

        for (Object[] record : salesRecords) {
            java.sql.Date sqlDateObj = (java.sql.Date) record[0];
            LocalDate saleDate = sqlDateObj.toLocalDate();
            String formattedDate = saleDate.format(outputFormatter);

            Integer nozzleId = (Integer) record[1];
            Double saleAmount = (Double) record[2];

            Nozzle nozzle = nozzleRepository.findById(nozzleId).orElse(null);
            if (nozzle == null) {
                log.warn("No nozzle found with ID: {}", nozzleId);
                continue;
            }

            String fuelType = nozzle.getFuelType();
            if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) {
                continue;
            }

            Double quantityKl = 0.0;
            List<String> priceList = fuelDetailsTableRepository.findLatestPriceByFuelType(fuelType, petrolPumpId);
            String priceStr = (priceList != null && !priceList.isEmpty()) ? priceList.get(0) : null;

            Double fuelPrice = null;
            try {
                if (priceStr != null) {
                    fuelPrice = Double.parseDouble(priceStr);
                }
            } catch (NumberFormatException e) {
                log.error("Invalid fuel price format for fuel type {}: {}", fuelType, priceStr);
                continue;
            }

            if (fuelPrice != null && fuelPrice > 0) {
                quantityKl = saleAmount / fuelPrice / 1000;
            }

            allTransactions.add(new DayWiseSalesAndPurchaseResponse(
                    formattedDate,
                    fuelType,
                    "Sale",
                    roundToThreeDecimalPlaces(quantityKl)
            ));
        }

        Map<String, Double> purchaseAggregatedMap = new HashMap<>();

        for (PurchaseDetails purchase : purchases) {
            LocalDate purchaseDate = purchase.getCreatedTime().toLocalDate();
            String dateStr = purchaseDate.format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));

            for (PurchaseFuelType fuel : purchase.getFuelDetails()) {
                String fuelType = fuel.getFuelType();
                if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelType)) continue;

                double quantityKl = 0;
                if (fuel.getLitres() != null) {
                    quantityKl = roundToThreeDecimalPlaces(fuel.getLitres() / 1000.0);
                }

                String key = dateStr + "|" + fuelType.toUpperCase();

                purchaseAggregatedMap.merge(key, quantityKl, Double::sum);
            }
        }

        for (Map.Entry<String, Double> entry : purchaseAggregatedMap.entrySet()) {
            String[] parts = entry.getKey().split("\\|");
            allTransactions.add(new DayWiseSalesAndPurchaseResponse(
                    parts[0],
                    parts[1],
                    "Purchase",
                    entry.getValue()
            ));
        }
        allTransactions.sort(Comparator.comparing(t -> LocalDate.parse(t.getDate(), outputFormatter)));

        return allTransactions;
    }


    @Override
    public NonFuelSalesAndPurchaseResponse getNonFuelSalesAndPurchase(Integer petrolPumpId, String productTypeFilter, String monthFilter) {
        LocalDateTime sixMonthsAgo = LocalDateTime.now().minusMonths(6);

        Double totalSalesQuantity = nonFuelSaleRepository.getTotalNonFuelSalesQuantity(petrolPumpId, sixMonthsAgo);
        if (totalSalesQuantity == null) totalSalesQuantity = 0.0;

        Double totalPurchaseQuantity = purchaseRepository.getLastSixMonthsNonFuelPurchaseQuantity(petrolPumpId, sixMonthsAgo);
        if (totalPurchaseQuantity == null) totalPurchaseQuantity = 0.0;

        Double creditCustomerSalesQuantity = creditRepository.getTotalNonFuelCreditSalesQuantity(petrolPumpId, sixMonthsAgo);
        if (creditCustomerSalesQuantity == null) creditCustomerSalesQuantity = 0.0;

        Double combinedSalesQuantity = totalSalesQuantity + creditCustomerSalesQuantity;

        List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyData =
                prepareNonFuelMonthlyData(petrolPumpId, productTypeFilter, monthFilter);

        List<DayWiseNonFuleSalesAndPurchaseResponse> dailyTransactions =
                prepareNonFuelDailyTransactions(petrolPumpId, productTypeFilter);

        return new NonFuelSalesAndPurchaseResponse(
                roundToThreeDecimalPlaces(combinedSalesQuantity / 1000),
                roundToThreeDecimalPlaces(totalPurchaseQuantity / 1000),
                monthlyData,
                dailyTransactions
        );
    }
    private List<DayWiseNonFuleSalesAndPurchaseResponse> prepareNonFuelDailyTransactions(Integer petrolPumpId, String productTypeFilter) {
        List<Object[]> dailySalesData = nonFuelSaleRepository.getDailyNonFuelSales(petrolPumpId);
        List<Object[]> dailyPurchaseData = purchaseRepository.getDailyNonFuelPurchases(petrolPumpId);

        DateTimeFormatter dbFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd"); // assuming DB date format
        DateTimeFormatter responseFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");

        List<DayWiseNonFuleSalesAndPurchaseResponse> salesResponses = dailySalesData.stream()
                .filter(data -> data.length >= 3)
                .map(data -> {
                    String rawDate = String.valueOf(data[0]);
                    String formattedDate = LocalDate.parse(rawDate, dbFormatter).format(responseFormatter);

                    String productType = String.valueOf(data[1]);
                    Double quantity = data[2] instanceof Number ? ((Number) data[2]).doubleValue() : 0.0;

                    return new DayWiseNonFuleSalesAndPurchaseResponse(
                            formattedDate,
                            productType,
                            "Sale",
                            quantity/1000
                    );
                })
                .filter(resp -> productTypeFilter == null || productTypeFilter.isBlank() || resp.getProductType().equalsIgnoreCase(productTypeFilter))
                .toList();

        List<DayWiseNonFuleSalesAndPurchaseResponse> purchaseResponses = dailyPurchaseData.stream()
                .filter(data -> data.length >= 3)
                .map(data -> {
                    String rawDate = String.valueOf(data[0]);
                    String formattedDate = LocalDate.parse(rawDate, dbFormatter).format(responseFormatter);

                    String productType = String.valueOf(data[1]);
                    Double quantity = data[2] instanceof Number ? ((Number) data[2]).doubleValue() : 0.0;

                    return new DayWiseNonFuleSalesAndPurchaseResponse(
                            formattedDate,
                            productType,
                            "Purchase",
                            quantity/1000
                    );
                })
                .filter(resp -> productTypeFilter == null || productTypeFilter.isBlank() || resp.getProductType().equalsIgnoreCase(productTypeFilter))
                .toList();

        List<Object[]> creditSalesData = creditRepository.getDailyNonFuelCreditSales(petrolPumpId, LocalDateTime.now().minusMonths(6));

        List<DayWiseNonFuleSalesAndPurchaseResponse> creditSalesResponses = creditSalesData.stream()
                .filter(data -> data.length >= 3)
                .map(data -> {
                    String rawDate = String.valueOf(data[0]);
                    String formattedDate = LocalDate.parse(rawDate, dbFormatter).format(responseFormatter);
                    String productType = String.valueOf(data[1]);
                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() : 0.0;

                    return new DayWiseNonFuleSalesAndPurchaseResponse(
                            formattedDate,
                            productType,
                            "Sale (Credit)",
                            quantity / 1000
                    );
                })
                .filter(resp -> productTypeFilter == null || productTypeFilter.isBlank() || resp.getProductType().equalsIgnoreCase(productTypeFilter))
                .toList();

        List<DayWiseNonFuleSalesAndPurchaseResponse> allResponses = new ArrayList<>();
        allResponses.addAll(salesResponses);
        allResponses.addAll(purchaseResponses);
        allResponses.addAll(creditSalesResponses);

        allResponses.sort(Comparator.comparing(DayWiseNonFuleSalesAndPurchaseResponse::getDate));
        return allResponses;
    }


    private List<MonthWiseNonFuleSalesAndPurchaseResponse> prepareNonFuelMonthlyData(Integer petrolPumpId, String productTypeFilter, String monthFilter) {
        DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("yyyy-MM");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");

        List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId, "Non-Fuel");
        List<Object[]> salesData = nonFuelSaleRepository.getMonthWiseNonFuelSales(petrolPumpId);

        Map<String, Double> salesMap = salesData.stream()
                .filter(data -> data.length > 1)
                .map(data -> {
                    String month = String.valueOf(data[0]);
                    String productType = (productTypeFilter != null) ? productTypeFilter.toLowerCase() : "unknown";
                    Double quantity = (data[1] instanceof Number) ? ((Number) data[1]).doubleValue() / 1000 : 0.0;
                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
                })
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
        Map<String, Double> purchaseMap = purchaseData.stream()
                .filter(data -> data.length > 2)
                .map(data -> {
                    String month = String.valueOf(data[0]);
                    String productType = String.valueOf(data[1]).toLowerCase();
                    Double quantity = 0.0;
                    if (data[2] instanceof BigDecimal)
                        quantity = ((BigDecimal) data[2]).doubleValue();
                    else if (data[2] instanceof Number)
                        quantity = ((Number) data[2]).doubleValue();

                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
                })
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
        Set<String> keys = new TreeSet<>();
        keys.addAll(salesMap.keySet());
        keys.addAll(purchaseMap.keySet());


        List<Object[]> creditMonthlySalesData = creditRepository.getMonthWiseNonFuelCreditSales(petrolPumpId);

        Map<String, Double> creditSalesMap = creditMonthlySalesData.stream()
                .filter(data -> data.length > 2)
                .map(data -> {
                    String month = String.valueOf(data[0]);
                    String productType = String.valueOf(data[1]).toLowerCase();
                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() / 1000 : 0.0;

                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
                })
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));

        keys.addAll(creditSalesMap.keySet());


        List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();

        for (String key : keys) {
            String[] parts = key.split("\\|");
            if (parts.length < 2) continue;

            String rawMonth = parts[0];
            String productType = parts[1];
            if (monthFilter != null && !monthFilter.isBlank() && !rawMonth.equals(monthFilter)) continue;
            if (productTypeFilter != null && !productTypeFilter.isBlank() && !productType.equalsIgnoreCase(productTypeFilter)) continue;

            YearMonth yearMonth = YearMonth.parse(rawMonth, monthFormatter);
            String formattedMonth = yearMonth.format(outputFormatter);

            Double salesKl = salesMap.getOrDefault(key, 0.0);
            Double purchaseKl = purchaseMap.getOrDefault(key, 0.0);

            monthlyResponses.add(new MonthWiseNonFuleSalesAndPurchaseResponse(
                    formattedMonth,
                    productType,
                    salesKl,
                    purchaseKl
            ));
        }
        return monthlyResponses;
    }

    @Override
    public CreditAndPaymentResponse getCreditAndPayment(Integer petrolPumpId, String month) {
        CreditAndPaymentResponse response = new CreditAndPaymentResponse();

        List<PaymentDashboardResponse> paymentDashboardResponses = paymentRepository.findPaymentsByPetrolPumpId(petrolPumpId);
        List<CreditDashboardResponse> creditResponses = creditAmountRepository.findCreditsByPetrolPumpId(petrolPumpId);

        response.setCreditResponses(creditResponses);
        response.setPaymentDashboardResponses(paymentDashboardResponses);

        response.setTotalCredit(creditResponses.stream()
                .mapToDouble(c -> c.getCreditAmount() != null ? c.getCreditAmount() : 0.0)
                .sum());

        response.setTotalPayment(paymentDashboardResponses.stream()
                .mapToDouble(p -> p.getPaymentAmount() != null ? p.getPaymentAmount() : 0.0)
                .sum());

        response.setMonthWiseRecordsResponses(fetchMonthWiseRecords(creditResponses, paymentDashboardResponses));

        LocalDate sixMonthsAgo = LocalDate.now().minusMonths(5).withDayOfMonth(1);

        List<Object[]> creditMonthData = creditAmountRepository.findMonthWiseCredits(petrolPumpId, sixMonthsAgo);
        List<MonthWiseRecordResponse> last6MonthCredits = creditMonthData.stream()
                .map(row -> {
                    int year = ((Number) row[0]).intValue();
                    int monthVal = ((Number) row[1]).intValue();
                    double amount = row[2] instanceof BigDecimal
                            ? ((BigDecimal) row[2]).doubleValue()
                            : ((Number) row[2]).doubleValue();
                    String monthName = YearMonth.of(year, monthVal).format(DateTimeFormatter.ofPattern("MMMM"));
                    return new MonthWiseRecordResponse(monthName, null, amount, 0.0);
                })
                .toList();

        List<Object[]> paymentMonthData = paymentRepository.findMonthWisePayments(petrolPumpId, sixMonthsAgo);
        List<MonthWiseRecordResponse> last6MonthPayments = paymentMonthData.stream()
                .map(row -> {
                    int year = ((Number) row[0]).intValue();
                    int monthVal = ((Number) row[1]).intValue();
                    double amount = row[2] instanceof BigDecimal
                            ? ((BigDecimal) row[2]).doubleValue()
                            : ((Number) row[2]).doubleValue();
                    String monthName = YearMonth.of(year, monthVal).format(DateTimeFormatter.ofPattern("MMMM"));
                    return new MonthWiseRecordResponse(monthName, null, 0.0, amount);
                })
                .toList();

        response.setMonthWiseRecordsResponses(Stream.concat(
                response.getMonthWiseRecordsResponses().stream(),
                Stream.concat(last6MonthCredits.stream(), last6MonthPayments.stream())
        ).collect(Collectors.toList()));

        System.out.println("Final Dashboard Response: " + response);
        return response;
    }

    private List<MonthWiseRecordResponse> fetchMonthWiseRecords(
            List<CreditDashboardResponse> creditResponses,
            List<PaymentDashboardResponse> paymentDashboardResponses) {

        Map<String, MonthWiseRecordResponse> monthRecords = new LinkedHashMap<>();

        DateTimeFormatter creditFormatter = DateTimeFormatter.ofPattern("MMMM");
        DateTimeFormatter paymentFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        // ✅ Process credit data
        for (CreditDashboardResponse c : creditResponses) {
            if (c.getCreditDate() != null) {
                String monthName = c.getCreditDate().format(creditFormatter);

                monthRecords.computeIfAbsent(monthName, m ->
                        new MonthWiseRecordResponse(monthName, c.getCreditCustomerName(), 0.0, 0.0));

                MonthWiseRecordResponse record = monthRecords.get(monthName);
                Double creditAmount = c.getCreditAmount() != null ? c.getCreditAmount() : 0.0;
                record.setCreditAmount(record.getCreditAmount() + creditAmount);
            }
        }

        // ✅ Process payment data
        for (PaymentDashboardResponse p : paymentDashboardResponses) {
            String createdDateStr = p.getCreatedDate();

            if (createdDateStr != null && !createdDateStr.isBlank()) {
                try {
                    String datePart = createdDateStr.split(" ")[0]; // get only date part
                    LocalDate date = LocalDate.parse(datePart, paymentFormatter);
                    String monthName = date.format(creditFormatter); // reuse "MMMM" formatter

                    monthRecords.computeIfAbsent(monthName, m ->
                            new MonthWiseRecordResponse(monthName, p.getCreditCustomerName(), 0.0, 0.0));

                    MonthWiseRecordResponse record = monthRecords.get(monthName);
                    Double paymentAmount = p.getPaymentAmount() != null ? p.getPaymentAmount() : 0.0;
                    record.setPaymentAmount(record.getPaymentAmount() + paymentAmount);
                } catch (DateTimeParseException e) {
                    System.err.println("Invalid date format in createdDate: " + createdDateStr);
                }
            }
        }

        return new ArrayList<>(monthRecords.values());
    }



//    @Override
//    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId) {
//        try {
//            if (petrolPumpId == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            // Step 1: Fetch available monthYears from DB
//            List<String> existingMonthYears = profitLossRepository.findMonthYearsByPetrolPumpId(petrolPumpId);
//
//            // Step 2: Generate last 6 month strings (latest first)
//            List<String> finalMonthList = new ArrayList<>();
//            YearMonth currentMonth = YearMonth.now();
//            int count = 0;
//            for (int i = 0; i < 12 && count < 6; i++) {
//                YearMonth target = currentMonth.minusMonths(i);
//                String formatted = target.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + target.getYear();
//                finalMonthList.add(formatted);
//                count++;
//            }
//            Collections.reverse(finalMonthList);
//
//            // Step 3: Fetch ProfitLoss data by available months
//            List<ProfitLoss> profitLossList = profitLossRepository.findByPetrolPumpIdAndMonthYearIn(petrolPumpId, finalMonthList);
//
//            // Step 4: Map <monthYear, ProfitLoss>
//            Map<String, ProfitLoss> profitLossMap = profitLossList.stream()
//                    .collect(Collectors.toMap(ProfitLoss::getMonthYear, pl -> pl));
//
//            // Step 5: Build response in requested format
//            List<Map<String, Object>> profitLossData = new ArrayList<>();
//
//            for (String month : finalMonthList) {
//                Map<String, Object> innerMap = new LinkedHashMap<>();
//                Map<String, Object> monthData = new LinkedHashMap<>();
//
//                monthData.put("month", month);
//
//                if (profitLossMap.containsKey(month)) {
//                    ProfitLoss pl = profitLossMap.get(month);
//                    monthData.put("profitLossData", Map.of(
//                            "dealerMargin", pl.getDealerMargin(),
//                            "totalFuelRevenue", pl.getTotalFuelRevenue(),
//                            "totalExpense", pl.getTotalExpense(),
//                            "miscellaneous", pl.getMiscellaneous(),
//                            "profitLoss", pl.getProfitAndLoss()
//                    ));
//                } else {
//                    monthData.put("profitLossData", null);
//                }
//
//                innerMap.put("monthYear", monthData);
//                profitLossData.add(innerMap);
//            }
//            return Map.of(EfuelConstants.MESSAGE,"Last six month profit loss data", "data", profitLossData, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//        } catch (RuntimeException e) {
//            log.error("Error on getting last six mont profit loss data: {}", e.getMessage());
//            throw e;
//        }
//
//    }



//    @Override
//    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId) {
//        try {
//            if (petrolPumpId == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            // Step 1: Get last 6 months (latest first)
//            List<String> finalMonthList = new ArrayList<>();
//            YearMonth currentMonth = YearMonth.now();
//            for (int i = 5; i >= 0; i--) {
//                YearMonth target = currentMonth.minusMonths(i);
//                String formatted = target.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + target.getYear();
//                finalMonthList.add(formatted);
//            }
//
//            // Step 2: Fetch ProfitLoss data by those months
//            List<ProfitLoss> profitLossList = profitLossRepository.findByPetrolPumpIdAndMonthYearIn(petrolPumpId, finalMonthList);
//
//            // Step 3: Map <monthYear, ProfitLoss>
//            Map<String, ProfitLoss> profitLossMap = profitLossList.stream()
//                    .collect(Collectors.toMap(ProfitLoss::getMonthYear, pl -> pl));
//
//            // Step 4: Build response list
//            List<Map<String, Object>> profitLossData = new ArrayList<>();
//
//            for (String month : finalMonthList) {
//                Map<String, Object> monthEntry = new LinkedHashMap<>();
//                monthEntry.put("monthYear", month);
//
//                if (profitLossMap.containsKey(month)) {
//                    ProfitLoss pl = profitLossMap.get(month);
//                    monthEntry.put("profitLossData", Map.of(
//                            "miscellaneous", pl.getMiscellaneous(),
//                            "totalExpense", pl.getTotalExpense(),
//                            "dealerMargin", pl.getDealerMargin(),
//                            "totalFuelRevenue", pl.getTotalFuelRevenue(),
//                            "totalNonFuelRevenue", pl.getTotalNonFuelRevenue(),
//                            "profitLoss", pl.getProfitAndLoss()
//                    ));
//                } else {
//                    monthEntry.put("profitLossData", null);
//                }
//
//                profitLossData.add(monthEntry);
//            }
//
//            return Map.of(
//                    EfuelConstants.MESSAGE, "Last six month profit loss data",
//                    "data", profitLossData,
//                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
//            );
//        } catch (RuntimeException e) {
//            log.error("Error on getting last six month profit loss data: {}", e.getMessage());
//            throw e;
//        }
//    }

    @Override
    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId, String year) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            if (year != null){
                // Step 1: Generate all months of that year
                List<String> allMonths = new ArrayList<>();
                for (int i = 1; i <= 12; i++) {
                    YearMonth ym = YearMonth.of(Integer.parseInt(year), i);
                    String formatted = ym.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + ym.getYear();
                    allMonths.add(formatted);
                }

                // Step 2: Fetch matching records
                List<ProfitLoss> profitLossList = profitLossRepository.findByPetrolPumpIdAndYear(petrolPumpId, year);

                // Step 3: Map them for quick access
                Map<String, ProfitLoss> profitLossMap = profitLossList.stream()
                        .collect(Collectors.toMap(ProfitLoss::getMonthYear, pl -> pl));

                // Step 4: Prepare response
                List<Map<String, Object>> resultList = new ArrayList<>();

                for (String month : allMonths) {
                    Map<String, Object> entry = new LinkedHashMap<>();
                    entry.put("monthYear", month);

                    if (profitLossMap.containsKey(month)) {
                        ProfitLoss pl = profitLossMap.get(month);
                        entry.put("profitLossData", Map.of(
                                "dealerMargin", pl.getDealerMargin(),
                                "totalFuelRevenue", pl.getTotalFuelRevenue(),
                                "totalExpense", pl.getTotalExpense(),
                                "totalNonFuelRevenue", pl.getTotalNonFuelRevenue(),
                                "miscellaneous", pl.getMiscellaneous(),
                                "profitLoss", pl.getProfitAndLoss()
                        ));
                    } else {
                        entry.put("profitLossData", null);
                    }

                    resultList.add(entry);
                }

                return Map.of(
                        EfuelConstants.MESSAGE, "Year-wise profit loss data",
                        "data", resultList,
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            }else {
                // Step 1: Get last 6 months (latest first)
                List<String> finalMonthList = new ArrayList<>();
                YearMonth currentMonth = YearMonth.now();
                for (int i = 12; i >= 0; i--) {
                    YearMonth target = currentMonth.minusMonths(i);
                    String formatted = target.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + target.getYear();
                    finalMonthList.add(formatted);
                }

                // Step 2: Fetch ProfitLoss data by those months
                List<ProfitLoss> profitLossList = profitLossRepository.findByPetrolPumpIdAndMonthYearIn(petrolPumpId, finalMonthList);

                // Step 3: Map <monthYear, ProfitLoss>
                Map<String, ProfitLoss> profitLossMap = profitLossList.stream()
                        .collect(Collectors.toMap(ProfitLoss::getMonthYear, pl -> pl));

                // Step 4: Build response list
                List<Map<String, Object>> profitLossData = new ArrayList<>();

                for (String month : finalMonthList) {
                    Map<String, Object> monthEntry = new LinkedHashMap<>();
                    monthEntry.put("monthYear", month);

                    if (profitLossMap.containsKey(month)) {
                        ProfitLoss pl = profitLossMap.get(month);
                        monthEntry.put("profitLossData", Map.of(
                                "miscellaneous", pl.getMiscellaneous(),
                                "totalExpense", pl.getTotalExpense(),
                                "dealerMargin", pl.getDealerMargin(),
                                "totalFuelRevenue", pl.getTotalFuelRevenue(),
                                "totalNonFuelRevenue", pl.getTotalNonFuelRevenue(),
                                "profitLoss", pl.getProfitAndLoss()
                        ));
                    } else {
                        monthEntry.put("profitLossData", null);
                    }

                    profitLossData.add(monthEntry);
                }

                return Map.of(
                        EfuelConstants.MESSAGE, "Last six month profit loss data",
                        "data", profitLossData,
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            }

        } catch (Exception e) {
            log.error("Error while getting yearly profit loss data: {}", e.getMessage());
            throw e;
        }
    }



}
