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
import java.sql.Timestamp;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.TextStyle;
import java.util.*;
import java.util.concurrent.atomic.AtomicReference;
import java.util.function.BiFunction;
import java.util.function.Function;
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

    private double roundToThreeDecimalPlaces(double value) {
        return Math.round(value * 1000.0) / 1000.0;
    }

//    @Override
//    public NonFuelSalesAndPurchaseResponse getNonFuelSalesAndPurchase(
//            Integer petrolPumpId, String productTypeFilter, String monthFilter, String yearFilter) {
//
//        LocalDateTime sixMonthsAgo = LocalDateTime.now().minusMonths(12);
//
//        Double totalSalesQuantity = nonFuelSaleRepository.getTotalNonFuelSalesQuantity(petrolPumpId, sixMonthsAgo);
//        if (totalSalesQuantity == null) totalSalesQuantity = 0.0;
//
//        Double totalPurchaseQuantity = purchaseRepository.getLastSixMonthsNonFuelPurchaseQuantity(petrolPumpId, sixMonthsAgo);
//        if (totalPurchaseQuantity == null) totalPurchaseQuantity = 0.0;
//
//        Double creditCustomerSalesQuantity = creditRepository.getTotalNonFuelCreditSalesQuantity(petrolPumpId, sixMonthsAgo);
//        if (creditCustomerSalesQuantity == null) creditCustomerSalesQuantity = 0.0;
//
//        Double combinedSalesQuantity = totalSalesQuantity + creditCustomerSalesQuantity;
//
//        List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyData =
//                prepareNonFuelMonthlyData(petrolPumpId, productTypeFilter, monthFilter, yearFilter);
//
//        List<DayWiseNonFuleSalesAndPurchaseResponse> dailyTransactions =
//                prepareNonFuelDailyTransactions(petrolPumpId, productTypeFilter, yearFilter);
//
//        return new NonFuelSalesAndPurchaseResponse(
//                roundToThreeDecimalPlaces(combinedSalesQuantity / 1000),
//                roundToThreeDecimalPlaces(totalPurchaseQuantity / 1000),
//                monthlyData,
//                dailyTransactions
//        );
//    }
//
//    private List<DayWiseNonFuleSalesAndPurchaseResponse> prepareNonFuelDailyTransactions(
//            Integer petrolPumpId, String productTypeFilter, String yearFilter) {
//
//        List<Object[]> dailySalesData = nonFuelSaleRepository.getDailyNonFuelSales(petrolPumpId);
//        List<Object[]> dailyPurchaseData = purchaseRepository.getDailyNonFuelPurchases(petrolPumpId);
//        List<Object[]> creditSalesData = creditRepository.getDailyNonFuelCreditSales(petrolPumpId, LocalDateTime.now().minusMonths(12));
//
//        DateTimeFormatter responseFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//
//        Function<Object, LocalDate> extractDate = dateObj -> {
//            if (dateObj == null) return null;
//            try {
//                if (dateObj instanceof String) {
//                    String dateStr = (String) dateObj;
//                    try {
//                        return LocalDate.parse(dateStr, DateTimeFormatter.ISO_LOCAL_DATE);
//                    } catch (DateTimeParseException e) {
//                        return LocalDateTime.parse(dateStr, DateTimeFormatter.ISO_LOCAL_DATE_TIME).toLocalDate();
//                    }
//                }
//                if (dateObj instanceof Timestamp) {
//                    return ((Timestamp) dateObj).toLocalDateTime().toLocalDate();
//                } else if (dateObj instanceof LocalDateTime) {
//                    return ((LocalDateTime) dateObj).toLocalDate();
//                } else if (dateObj instanceof LocalDate) {
//                    return (LocalDate) dateObj;
//                }
//                return LocalDate.parse(dateObj.toString());
//            } catch (Exception ex) {
//                return null;
//            }
//        };
//
//        List<DayWiseNonFuleSalesAndPurchaseResponse> allResponses = new ArrayList<>();
//
//        BiFunction<Object[], String, DayWiseNonFuleSalesAndPurchaseResponse> buildResponse = (data, type) -> {
//            if (data.length < 3) return null;
//            LocalDate date = extractDate.apply(data[0]);
//            if (date == null) return null;
//
//            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(date.getYear()).equals(yearFilter)) {
//                return null;
//            }
//
//            String formattedDate = date.format(responseFormatter);
//            String productType = String.valueOf(data[1]);
//            Double quantityKl = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() / 1000 : 0.0;
//
//            if (productTypeFilter != null && !productTypeFilter.isBlank() && !productType.equalsIgnoreCase(productTypeFilter)) {
//                return null;
//            }
//
//            return new DayWiseNonFuleSalesAndPurchaseResponse(formattedDate, productType, type, quantityKl);
//        };
//
//        dailySalesData.stream()
//                .map(data -> buildResponse.apply(data, "Sale"))
//                .filter(Objects::nonNull)
//                .forEach(allResponses::add);
//
//        dailyPurchaseData.stream()
//                .map(data -> buildResponse.apply(data, "Purchase"))
//                .filter(Objects::nonNull)
//                .forEach(allResponses::add);
//
//        creditSalesData.stream()
//                .map(data -> buildResponse.apply(data, "Sale (Credit)"))
//                .filter(Objects::nonNull)
//                .forEach(allResponses::add);
//
//        allResponses.sort(Comparator.comparing(t -> LocalDate.parse(t.getDate(), responseFormatter)));
//
//        return allResponses;
//    }
//
//    private List<MonthWiseNonFuleSalesAndPurchaseResponse> prepareNonFuelMonthlyData(
//            Integer petrolPumpId, String productTypeFilter, String monthFilter, String yearFilter) {
//
//        DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("yyyy-MM");
//        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");
//
//        List<Object[]> salesData = nonFuelSaleRepository.getMonthWiseNonFuelSales(petrolPumpId);
//        List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId, "Non-Fuel");
//        List<Object[]> creditSalesData = creditRepository.getMonthWiseNonFuelCreditSales(petrolPumpId);
//
//        Map<String, Double> salesMap = salesData.stream()
//                .filter(data -> data.length > 2)
//                .map(data -> {
//                    String month = String.valueOf(data[0]);
//                    String productType = String.valueOf(data[1]).toLowerCase();
//                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() / 1000 : 0.0;
//                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
//                })
//                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
//
//        Map<String, Double> purchaseMap = purchaseData.stream()
//                .filter(data -> data.length > 2)
//                .map(data -> {
//                    String month = String.valueOf(data[0]);
//                    String productType = String.valueOf(data[1]).toLowerCase();
//                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() : 0.0;
//                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
//                })
//                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
//
//        Map<String, Double> creditSalesMap = creditSalesData.stream()
//                .filter(data -> data.length > 2)
//                .map(data -> {
//                    String month = String.valueOf(data[0]);
//                    String productType = String.valueOf(data[1]).toLowerCase();
//                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() / 1000 : 0.0;
//                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
//                })
//                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
//
//        Set<String> keys = new TreeSet<>();
//        keys.addAll(salesMap.keySet());
//        keys.addAll(purchaseMap.keySet());
//        keys.addAll(creditSalesMap.keySet());
//
//        List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();
//
//        for (String key : keys) {
//            String[] parts = key.split("\\|");
//            if (parts.length < 2) continue;
//
//            String rawMonth = parts[0];
//            String productType = parts[1];
//
//            YearMonth yearMonth = YearMonth.parse(rawMonth, monthFormatter);
//
//            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(yearMonth.getYear()).equals(yearFilter)) continue;
//            if (monthFilter != null && !monthFilter.isBlank() && !rawMonth.equals(monthFilter)) continue;
//            if (productTypeFilter != null && !productTypeFilter.isBlank() && !productType.equalsIgnoreCase(productTypeFilter)) continue;
//
//            String formattedMonth = yearMonth.format(outputFormatter);
//
//            Double salesKl = salesMap.getOrDefault(key, 0.0) + creditSalesMap.getOrDefault(key, 0.0);
//            Double purchaseKl = purchaseMap.getOrDefault(key, 0.0);
//
//            monthlyResponses.add(new MonthWiseNonFuleSalesAndPurchaseResponse(
//                    formattedMonth,
//                    productType,
//                    salesKl,
//                    purchaseKl
//            ));
//        }
//
//        return monthlyResponses;
//    }


    @Override
    public NonFuelSalesAndPurchaseResponse getNonFuelSalesAndPurchase(
            Integer petrolPumpId, String productTypeFilter, String monthFilter, String yearFilter) {

        LocalDateTime sixMonthsAgo = LocalDateTime.now().minusMonths(12);

        Double totalSalesQuantity = nonFuelSaleRepository.getTotalNonFuelSalesQuantity(petrolPumpId, sixMonthsAgo);
        if (totalSalesQuantity == null) totalSalesQuantity = 0.0;

        Double totalPurchaseQuantity = purchaseRepository.getLastSixMonthsNonFuelPurchaseQuantity(petrolPumpId, sixMonthsAgo);
        if (totalPurchaseQuantity == null) totalPurchaseQuantity = 0.0;

        Double creditCustomerSalesQuantity = creditRepository.getTotalNonFuelCreditSalesQuantity(petrolPumpId, sixMonthsAgo);
        if (creditCustomerSalesQuantity == null) creditCustomerSalesQuantity = 0.0;

        Double combinedSalesQuantity = totalSalesQuantity + creditCustomerSalesQuantity;

        List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyData =
                prepareNonFuelMonthlyData(petrolPumpId, productTypeFilter, monthFilter, yearFilter);

        List<DayWiseNonFuleSalesAndPurchaseResponse> dailyTransactions =
                prepareNonFuelDailyTransactions(petrolPumpId, productTypeFilter, yearFilter);

        return new NonFuelSalesAndPurchaseResponse(
                combinedSalesQuantity,
                totalPurchaseQuantity,
                monthlyData,
                dailyTransactions
        );
    }

    private List<DayWiseNonFuleSalesAndPurchaseResponse> prepareNonFuelDailyTransactions(
            Integer petrolPumpId, String productTypeFilter, String yearFilter) {

        List<Object[]> dailySalesData = nonFuelSaleRepository.getDailyNonFuelSales(petrolPumpId);
        List<Object[]> dailyPurchaseData = purchaseRepository.getDailyNonFuelPurchases(petrolPumpId);
        List<Object[]> creditSalesData = creditRepository.getDailyNonFuelCreditSales(petrolPumpId, LocalDateTime.now().minusMonths(12));

        DateTimeFormatter responseFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");

        Function<Object, LocalDate> extractDate = dateObj -> {
            if (dateObj == null) return null;
            try {
                if (dateObj instanceof String) {
                    String dateStr = (String) dateObj;
                    try {
                        return LocalDate.parse(dateStr, DateTimeFormatter.ISO_LOCAL_DATE);
                    } catch (DateTimeParseException e) {
                        return LocalDateTime.parse(dateStr, DateTimeFormatter.ISO_LOCAL_DATE_TIME).toLocalDate();
                    }
                }
                if (dateObj instanceof Timestamp) {
                    return ((Timestamp) dateObj).toLocalDateTime().toLocalDate();
                } else if (dateObj instanceof LocalDateTime) {
                    return ((LocalDateTime) dateObj).toLocalDate();
                } else if (dateObj instanceof LocalDate) {
                    return (LocalDate) dateObj;
                }
                return LocalDate.parse(dateObj.toString());
            } catch (Exception ex) {
                return null;
            }
        };

        List<DayWiseNonFuleSalesAndPurchaseResponse> allResponses = new ArrayList<>();

        BiFunction<Object[], String, DayWiseNonFuleSalesAndPurchaseResponse> buildResponse = (data, type) -> {
            if (data.length < 3) return null;
            LocalDate date = extractDate.apply(data[0]);
            if (date == null) return null;

            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(date.getYear()).equals(yearFilter)) {
                return null;
            }

            String formattedDate = date.format(responseFormatter);
            String productType = String.valueOf(data[1]);
            Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() : 0.0;

            if (productTypeFilter != null && !productTypeFilter.isBlank() && !productType.equalsIgnoreCase(productTypeFilter)) {
                return null;
            }

            return new DayWiseNonFuleSalesAndPurchaseResponse(formattedDate, productType, type, quantity);
        };

        dailySalesData.stream()
                .map(data -> buildResponse.apply(data, "Sale"))
                .filter(Objects::nonNull)
                .forEach(allResponses::add);

        dailyPurchaseData.stream()
                .map(data -> buildResponse.apply(data, "Purchase"))
                .filter(Objects::nonNull)
                .forEach(allResponses::add);

        creditSalesData.stream()
                .map(data -> buildResponse.apply(data, "Sale (Credit)"))
                .filter(Objects::nonNull)
                .forEach(allResponses::add);

        allResponses.sort(Comparator.comparing(t -> LocalDate.parse(t.getDate(), responseFormatter)));

        return allResponses;
    }

    private List<MonthWiseNonFuleSalesAndPurchaseResponse> prepareNonFuelMonthlyData(
            Integer petrolPumpId, String productTypeFilter, String monthFilter, String yearFilter) {

        DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("yyyy-MM");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");

        List<Object[]> salesData = nonFuelSaleRepository.getMonthWiseNonFuelSales(petrolPumpId);
        List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId, "Non-fuel");
            log.info(purchaseData.toString());
        List<Object[]> creditSalesData = creditRepository.getMonthWiseNonFuelCreditSales(petrolPumpId);

        Map<String, Double> salesMap = salesData.stream()
                .filter(data -> data.length > 2)
                .map(data -> {
                    String month = String.valueOf(data[0]);
                    String productType = String.valueOf(data[1]).toLowerCase();
                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() : 0.0;
                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
                })
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));

        Map<String, Double> purchaseMap = purchaseData.stream()
                .filter(data -> data.length > 2)
                .map(data -> {
                    String month = String.valueOf(data[0]);
                    String productType = String.valueOf(data[1]).toLowerCase();
                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() : 0.0;
                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
                })
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));

        Map<String, Double> creditSalesMap = creditSalesData.stream()
                .filter(data -> data.length > 2)
                .map(data -> {
                    String month = String.valueOf(data[0]);
                    String productType = String.valueOf(data[1]).toLowerCase();
                    Double quantity = (data[2] instanceof Number) ? ((Number) data[2]).doubleValue() : 0.0;
                    return new AbstractMap.SimpleEntry<>(month + "|" + productType, quantity);
                })
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));

        Set<String> keys = new TreeSet<>();
        keys.addAll(salesMap.keySet());
        keys.addAll(purchaseMap.keySet());
        keys.addAll(creditSalesMap.keySet());

        List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();

        for (String key : keys) {
            String[] parts = key.split("\\|");
            if (parts.length < 2) continue;

            String rawMonth = parts[0];
            String productType = parts[1];

            YearMonth yearMonth = YearMonth.parse(rawMonth, monthFormatter);

            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(yearMonth.getYear()).equals(yearFilter)) continue;
            if (monthFilter != null && !monthFilter.isBlank() && !rawMonth.equals(monthFilter)) continue;
            if (productTypeFilter != null && !productTypeFilter.isBlank() && !productType.equalsIgnoreCase(productTypeFilter)) continue;

            String formattedMonth = yearMonth.format(outputFormatter);

            Double sales = salesMap.getOrDefault(key, 0.0) + creditSalesMap.getOrDefault(key, 0.0);
            Double purchase = purchaseMap.getOrDefault(key, 0.0);

            monthlyResponses.add(new MonthWiseNonFuleSalesAndPurchaseResponse(
                    formattedMonth,
                    productType,
                    null,
                    sales,
                    purchase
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

        LocalDate sixMonthsAgo = LocalDate.now().minusMonths(11).withDayOfMonth(1);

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

        for (PaymentDashboardResponse p : paymentDashboardResponses) {
            String createdDateStr = p.getCreatedDate();

            if (createdDateStr != null && !createdDateStr.isBlank()) {
                try {
                    String datePart = createdDateStr.split(" ")[0];
                    LocalDate date = LocalDate.parse(datePart, paymentFormatter);
                    String monthName = date.format(creditFormatter);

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
    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId, String year, String monthName) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            if (year != null && monthName != null){
                String monthYear = monthName + "-" + year;
                Optional<ProfitLoss> profitLossOpt = Optional.ofNullable(profitLossRepository.findByPetrolPumpIdAndMonthYear(petrolPumpId, monthYear));

                Map<String, Object> monthData = new LinkedHashMap<>();
                monthData.put("monthYear", monthYear);

                if (profitLossOpt.isPresent()) {
                    ProfitLoss pl = profitLossOpt.get();
                    monthData.put("profitLossData", Map.of(
                            "dealerMargin", pl.getDealerMargin(),
                            "totalFuelRevenue", pl.getTotalFuelRevenue(),
                            "totalExpense", pl.getTotalExpense(),
                            "totalNonFuelRevenue", pl.getTotalNonFuelRevenue(),
                            "miscellaneous", pl.getMiscellaneous(),
                            "profitLoss", pl.getProfitAndLoss()
                    ));
                } else {
                    monthData.put("profitLossData", null);
                }
                return Map.of(
                        EfuelConstants.MESSAGE, "Month-wise profit loss data",
                        "data", List.of(monthData),
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );

            }
            else if (year != null){
                List<String> allMonths = new ArrayList<>();
                for (int i = 1; i <= 12; i++) {
                    YearMonth ym = YearMonth.of(Integer.parseInt(year), i);
                    String formatted = ym.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + ym.getYear();
                    allMonths.add(formatted);
                }
                List<ProfitLoss> profitLossList = profitLossRepository.findByPetrolPumpIdAndYear(petrolPumpId, year);

                Map<String, ProfitLoss> profitLossMap = profitLossList.stream()
                        .collect(Collectors.toMap(ProfitLoss::getMonthYear, pl -> pl));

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
            }
            else {
                List<String> finalMonthList = new ArrayList<>();
                YearMonth currentMonth = YearMonth.now();
                for (int i = 12; i >= 0; i--) {
                    YearMonth target = currentMonth.minusMonths(i);
                    String formatted = target.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + target.getYear();
                    finalMonthList.add(formatted);
                }

                List<ProfitLoss> profitLossList = profitLossRepository.findByPetrolPumpIdAndMonthYearIn(petrolPumpId, finalMonthList);

                Map<String, ProfitLoss> profitLossMap = profitLossList.stream()
                        .collect(Collectors.toMap(ProfitLoss::getMonthYear, pl -> pl));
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

//    @Override
//    public FuelSalesAndPurchaseResponse getFuelSalesAndPurchase(
//            Integer petrolPumpId, String fuelTypeFilter, String monthFilter, String yearFilter) {
//
//        LocalDateTime yearAgo = LocalDateTime.now().minusMonths(12);
//        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//        String yearAgoStr = yearAgo.format(formatter);
//        log.info("Year ago date string: {}", yearAgoStr);
//
//        Double totalLitres = purchaseRepository.getTotalFuelPurchaseLitresInLastSixMonths(petrolPumpId, yearAgo);
//        log.info("Total litres purchased: {}", totalLitres);
//
//        if (totalLitres == null) totalLitres = 0.0;
//
//        List<Object[]> fuelSales = nozzleReadingRepository.getFuelSalesAmountAndNozzleId(petrolPumpId, yearAgoStr);
//        log.info("Fetched {} fuel sales records", fuelSales.size());
//
//        AtomicReference<Double> totalFuelQty = new AtomicReference<>(0.0);
//
//        List<FuelSaleResponse> fuelSaleResponses = fuelSales.stream()
//                .map(row -> {
//                    Double saleAmount = (Double) row[0];
//                    Integer nozzleId = (Integer) row[1];
//
//                    return nozzleRepository.findById(nozzleId)
//                            .map(nozzle -> {
//                                String fuelType = nozzle.getFuelType();
//                                if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) {
//                                    return null;
//                                }
//
//                                List<String> priceList = fuelDetailsTableRepository.findLatestPriceByFuelType(fuelType, petrolPumpId);
//                                String priceStr = (priceList != null && !priceList.isEmpty()) ? priceList.get(0) : null;
//                                Double fuelPrice = (priceStr != null) ? Double.parseDouble(priceStr) : null;
//
//                                if (fuelPrice == null || fuelPrice <= 0) return null;
//
//                                double quantity = saleAmount / fuelPrice;
//                                totalFuelQty.updateAndGet(v -> v + quantity);
//
//                                return new FuelSaleResponse(fuelType, saleAmount, quantity);
//                            })
//                            .orElse(null);
//                })
//                .filter(Objects::nonNull)
//                .distinct()
//                .toList();
//
//        Double totalSaleKl = roundToThreeDecimalPlaces(totalFuelQty.get() / 1000);
//        Double totalPurchaseKl = roundToThreeDecimalPlaces(totalLitres / 1000);
//
//        return new FuelSalesAndPurchaseResponse(
//                totalSaleKl,
//                totalPurchaseKl,
//                prepareMonthlyData(petrolPumpId, fuelTypeFilter, monthFilter, yearFilter),
//                prepareDailyTransactions(petrolPumpId, fuelTypeFilter, yearFilter)
//        );
//    }
//    private List<MonthWiseSalesAndPurchaseResponse> prepareMonthlyData(
//            Integer petrolPumpId, String fuelTypeFilter, String monthFilter, String yearFilter) {
//
//        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");
//
//        List<Object[]> salesData = nozzleReadingRepository.getMonthWiseSalesGroupedByFuelType(petrolPumpId);
//        List<Object[]> purchaseData = purchaseRepository.getMonthWiseFuelPurchase(petrolPumpId);
//
//        Map<String, Double> salesMap = salesData.stream()
//                .filter(data -> fuelTypeFilter == null || fuelTypeFilter.equalsIgnoreCase((String) data[1]))
//                .collect(Collectors.toMap(
//                        data -> data[0] + "|" + ((String) data[1]).toUpperCase(),
//                        data -> data[2] != null ? ((Double) data[2]) / 1000 : 0.0,
//                        Double::sum
//                ));
//
//        Map<String, Double> purchaseMap = purchaseData.stream()
//                .filter(data -> data.length > 1)
//                .filter(data -> fuelTypeFilter == null || fuelTypeFilter.equalsIgnoreCase((String) data[1]))
//                .collect(Collectors.toMap(
//                        data -> data[0] + "|" + ((String) data[1]).toUpperCase(),
//                        data -> (data.length > 2 && data[2] != null && data[2] instanceof Double) ? ((Double) data[2]) / 1000 : 0.0,
//                        Double::sum
//                ));
//
//        Set<String> allKeys = new TreeSet<>();
//        allKeys.addAll(salesMap.keySet());
//        allKeys.addAll(purchaseMap.keySet());
//
//        List<MonthWiseSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();
//
//        for (String key : allKeys) {
//            String[] parts = key.split("\\|");
//            String monthStr = parts[0];
//            String fuelType = parts[1];
//
//            YearMonth yearMonth = YearMonth.parse(monthStr, DateTimeFormatter.ofPattern("yyyy-MM"));
//            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(yearMonth.getYear()).equals(yearFilter)) continue;
//            if (monthFilter != null && !monthStr.startsWith(monthFilter)) continue;
//
//            String formattedMonth = yearMonth.format(outputFormatter);
//            Double salesKl = salesMap.getOrDefault(key, 0.0);
//            Double purchaseKl = purchaseMap.getOrDefault(key, 0.0);
//
//            monthlyResponses.add(new MonthWiseSalesAndPurchaseResponse(
//                    formattedMonth,
//                    fuelType,
//                    roundToThreeDecimalPlaces(salesKl),
//                    roundToThreeDecimalPlaces(purchaseKl)
//            ));
//        }
//        return monthlyResponses;
//    }
//
//
//    private List<DayWiseSalesAndPurchaseResponse> prepareDailyTransactions(
//            Integer petrolPumpId, String fuelTypeFilter, String yearFilter) {
//
//        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//
//        List<Object[]> salesRecords = nozzleReadingRepository.getAllDailySalesAmountAndNozzleIdWithDate(petrolPumpId);
//        List<PurchaseDetails> purchases = purchaseRepository.findAllByPetrolPumpIdAndTypeWithFuel(petrolPumpId, "Fuel");
//
//        Map<String, Double> salesMap = new HashMap<>();
//        Map<String, Double> purchaseMap = new HashMap<>();
//        for (Object[] record : salesRecords) {
////            java.sql.Date sqlDateObj = (java.sql.Date) record[0];
////            LocalDate saleDate = sqlDateObj.toLocalDate();
//            java.util.Date utilDate = (java.util.Date) record[0];
//            Instant instant = Instant.ofEpochMilli(utilDate.getTime());
//            LocalDate saleDate = instant.atZone(ZoneId.systemDefault()).toLocalDate();
//
//            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(saleDate.getYear()).equals(yearFilter)) continue;
//            String formattedDate = saleDate.format(outputFormatter);
//
//            Integer nozzleId = (Integer) record[1];
//            Double saleAmount = (Double) record[2];
//
//            Nozzle nozzle = nozzleRepository.findById(nozzleId).orElse(null);
//            if (nozzle == null) continue;
//
//            String fuelType = nozzle.getFuelType().toUpperCase();
//            if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) continue;
//
//            List<String> priceList = fuelDetailsTableRepository.findLatestPriceByFuelType(fuelType, petrolPumpId);
//            Double fuelPrice = (priceList != null && !priceList.isEmpty()) ? Double.parseDouble(priceList.get(0)) : null;
//
//            Double quantityKl = (fuelPrice != null && fuelPrice > 0) ? saleAmount / fuelPrice / 1000 : 0;
//            String key = formattedDate + "|" + fuelType;
//
//            salesMap.merge(key, quantityKl, Double::sum);
//        }
//        for (PurchaseDetails purchase : purchases) {
//            LocalDate purchaseDate = purchase.getCreatedTime().toLocalDate();
//            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(purchaseDate.getYear()).equals(yearFilter)) continue;
//            String formattedDate = purchaseDate.format(outputFormatter);
//
//            for (PurchaseFuelType fuel : purchase.getFuelDetails()) {
//                String fuelType = fuel.getFuelType().toUpperCase();
//                if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) continue;
//
//                Double quantityKl = (fuel.getLitres() != null) ? fuel.getLitres() / 1000.0 : 0;
//                String key = formattedDate + "|" + fuelType;
//
//                purchaseMap.merge(key, quantityKl, Double::sum);
//            }
//        }
//
//        Set<String> allKeys = new TreeSet<>();
//        allKeys.addAll(salesMap.keySet());
//        allKeys.addAll(purchaseMap.keySet());
//
//        List<DayWiseSalesAndPurchaseResponse> allTransactions = new ArrayList<>();
//
//        for (String key : allKeys) {
//            String[] parts = key.split("\\|");
//            String dateStr = parts[0];
//            String fuelType = parts[1];
//
//            Double salesQty = salesMap.getOrDefault(key, 0.0);
//            Double purchaseQty = purchaseMap.getOrDefault(key, 0.0);
//
//            if (salesQty > 0) {
//                allTransactions.add(new DayWiseSalesAndPurchaseResponse(
//                        dateStr, fuelType, "Sale", roundToThreeDecimalPlaces(salesQty)
//                ));
//            }
//            if (purchaseQty > 0) {
//                allTransactions.add(new DayWiseSalesAndPurchaseResponse(
//                        dateStr, fuelType, "Purchase", roundToThreeDecimalPlaces(purchaseQty)
//                ));
//            }
//        }
//
//        allTransactions.sort(Comparator.comparing(t -> LocalDate.parse(t.getDate(), outputFormatter)));
//        return allTransactions;
//    }
//
//

    @Override
    public FuelSalesAndPurchaseResponse getFuelSalesAndPurchase(
            Integer petrolPumpId, String fuelTypeFilter, String monthFilter, String yearFilter) {

        LocalDateTime yearAgo = LocalDateTime.now().minusMonths(12);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        String yearAgoStr = yearAgo.format(formatter);
        log.info("Year ago date string: {}", yearAgoStr);

        // ✅ 1. Fetch purchase total in one query
        Double totalLitres = purchaseRepository.getTotalFuelPurchaseLitresInLastSixMonths(petrolPumpId, yearAgo);
        if (totalLitres == null) totalLitres = 0.0;

        // ✅ 2. Fetch sales records in one query
        List<Object[]> fuelSales = nozzleReadingRepository.getFuelSalesAmountAndNozzleId(petrolPumpId, yearAgoStr);
        log.info("Fetched {} fuel sales records", fuelSales.size());

        // ✅ 3. Preload nozzles for this pump in one query
        Map<Integer, String> nozzleFuelMap = nozzleRepository.findByPetrolPumpId(petrolPumpId).stream()
                .collect(Collectors.toMap(Nozzle::getId, Nozzle::getFuelType));

        Map<String, Double> fuelPriceMap = fuelDetailsTableRepository.findLatestPriceByFuelType(petrolPumpId).stream()
                .collect(Collectors.toMap(
                        f -> f.getFuelType().toUpperCase(),
                        FuelDetailsTable::getPrice,
                        (oldV, newV) -> newV
                ));


        // ✅ 5. Process sales data in memory without extra queries
        AtomicReference<Double> totalFuelQty = new AtomicReference<>(0.0);
        List<FuelSaleResponse> fuelSaleResponses = fuelSales.stream()
                .map(row -> {
                    Double saleAmount = (Double) row[0];
                    Integer nozzleId = (Integer) row[1];

                    String fuelType = nozzleFuelMap.get(nozzleId);
                    if (fuelType == null) return null;

                    if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) {
                        return null;
                    }

                    Double fuelPrice = fuelPriceMap.get(fuelType.toUpperCase());
                    if (fuelPrice == null || fuelPrice <= 0) return null;

                    double quantity = saleAmount / fuelPrice;
                    totalFuelQty.updateAndGet(v -> v + quantity);

                    return new FuelSaleResponse(fuelType, saleAmount, quantity);
                })
                .filter(Objects::nonNull)
                .distinct()
                .toList();

        List<MonthWiseSalesAndPurchaseResponse> monthlyData =
                prepareMonthlyData(petrolPumpId, fuelTypeFilter, monthFilter, yearFilter);

        // 🔑 Now calculate total sales/purchase from monthlyData
        double totalSalesKl = monthlyData.stream()
                .mapToDouble(MonthWiseSalesAndPurchaseResponse::getSalesKl)
                .sum();

        double totalPurchaseKl = monthlyData.stream()
                .mapToDouble(MonthWiseSalesAndPurchaseResponse::getPurchaseKl)
                .sum();

        return new FuelSalesAndPurchaseResponse(
                roundToThreeDecimalPlaces(totalSalesKl),
                roundToThreeDecimalPlaces(totalPurchaseKl),
                monthlyData,
                prepareDailyTransactions(petrolPumpId, fuelTypeFilter, yearFilter)
        );
    }

    /**
     * Optimized monthly data preparation
     */
    private List<MonthWiseSalesAndPurchaseResponse> prepareMonthlyData(
            Integer petrolPumpId, String fuelTypeFilter, String monthFilter, String yearFilter) {

        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");
        DateTimeFormatter ymFormatter = DateTimeFormatter.ofPattern("yyyy-MM");

        // ✅ fetch all fuel types dynamically
        List<String> allFuelTypes = fuelDetailsTableRepository.findFuelTypesByPetrolPumpId(petrolPumpId)
                .stream()
                .map(String::toUpperCase)
                .distinct()
                .toList();

        List<Object[]> salesData = nozzleReadingRepository.getMonthWiseSalesGroupedByFuelType(petrolPumpId);
        List<Object[]> purchaseData = purchaseRepository.getMonthWiseFuelPurchase(petrolPumpId);

        Map<String, Double> salesMap = new HashMap<>();
        Map<String, Double> purchaseMap = new HashMap<>();
        Set<String> allMonths = new HashSet<>();

        // build sales map
        for (Object[] data : salesData) {
            String fuelType = ((String) data[1]).toUpperCase();
            if (fuelTypeFilter == null || fuelTypeFilter.equalsIgnoreCase(fuelType)) {
                String month = (String) data[0];
                String key = month + "|" + fuelType;
                double value = data[2] != null ? ((Double) data[2]) / 1000 : 0.0;
                salesMap.merge(key, value, Double::sum);
                allMonths.add(month);
            }
        }

        // build purchase map
        for (Object[] data : purchaseData) {
            if (data.length > 1) {
                String fuelType = ((String) data[1]).toUpperCase();
                if (fuelTypeFilter == null || fuelTypeFilter.equalsIgnoreCase(fuelType)) {
                    String month = (String) data[0];
                    String key = month + "|" + fuelType;
                    double value = (data.length > 2 && data[2] != null && data[2] instanceof Double)
                            ? ((Double) data[2]) / 1000 : 0.0;
                    purchaseMap.merge(key, value, Double::sum);
                    allMonths.add(month);
                }
            }
        }

        List<MonthWiseSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();

        for (String monthStr : allMonths) {
            YearMonth yearMonth = YearMonth.parse(monthStr, ymFormatter);

            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(yearMonth.getYear()).equals(yearFilter)) {
                continue;
            }
            if (monthFilter != null && !monthStr.endsWith("-" + String.format("%02d", Month.valueOf(monthFilter.toUpperCase()).getValue()))) {
                continue;
            }

            String formattedMonth = yearMonth.format(outputFormatter);

            double totalSales = 0.0;
            double totalPurchase = 0.0;

            // ✅ add individual fuel type records
            for (String fuelType : allFuelTypes) {
                String key = monthStr + "|" + fuelType;

                double salesKl = salesMap.getOrDefault(key, 0.0);
                double purchaseKl = purchaseMap.getOrDefault(key, 0.0);

                totalSales += salesKl;
                totalPurchase += purchaseKl;

                monthlyResponses.add(new MonthWiseSalesAndPurchaseResponse(
                        formattedMonth,
                        fuelType,
                        roundToThreeDecimalPlaces(salesKl),
                        roundToThreeDecimalPlaces(purchaseKl)
                ));
            }
        }

        return monthlyResponses;
    }

    /**
     * Optimized daily transactions
     */
    private List<DayWiseSalesAndPurchaseResponse> prepareDailyTransactions(
            Integer petrolPumpId, String fuelTypeFilter, String yearFilter) {

        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");

        // ✅ preload nozzles and prices once
        Map<Integer, String> nozzleFuelMap = nozzleRepository.findByPetrolPumpId(petrolPumpId).stream()
                .collect(Collectors.toMap(Nozzle::getId, Nozzle::getFuelType));

        Map<String, Double> fuelPriceMap = fuelDetailsTableRepository.findLatestPriceByFuelType(petrolPumpId).stream()
                .collect(Collectors.toMap(
                        f -> f.getFuelType().toUpperCase(),
                        FuelDetailsTable::getPrice,
                        (oldV, newV) -> newV
                ));

        List<Object[]> salesRecords = nozzleReadingRepository.getAllDailySalesAmountAndNozzleIdWithDate(petrolPumpId);
        List<PurchaseDetails> purchases = purchaseRepository.findAllByPetrolPumpIdAndTypeWithFuel(petrolPumpId, "Fuel");

        Map<String, Double> salesMap = new HashMap<>();
        Map<String, Double> purchaseMap = new HashMap<>();

        for (Object[] record : salesRecords) {
            java.util.Date utilDate = (java.util.Date) record[0];
            Instant instant = Instant.ofEpochMilli(utilDate.getTime());
            LocalDate saleDate = instant.atZone(ZoneId.systemDefault()).toLocalDate();

            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(saleDate.getYear()).equals(yearFilter))
                continue;

            String formattedDate = saleDate.format(outputFormatter);

            Integer nozzleId = (Integer) record[1];
            Double saleAmount = (Double) record[2];

            String fuelType = nozzleFuelMap.get(nozzleId);
            if (fuelType == null) continue;

            if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) continue;

            Double fuelPrice = fuelPriceMap.get(fuelType.toUpperCase());
            Double quantityKl = (fuelPrice != null && fuelPrice > 0) ? saleAmount / fuelPrice / 1000 : 0;

            String key = formattedDate + "|" + fuelType;
            salesMap.merge(key, quantityKl, Double::sum);
        }

        for (PurchaseDetails purchase : purchases) {
            LocalDate purchaseDate = purchase.getCreatedTime().toLocalDate();
            if (yearFilter != null && !yearFilter.isBlank() && !String.valueOf(purchaseDate.getYear()).equals(yearFilter))
                continue;

            String formattedDate = purchaseDate.format(outputFormatter);

            for (PurchaseFuelType fuel : purchase.getFuelDetails()) {
                String fuelType = fuel.getFuelType().toUpperCase();
                if (fuelTypeFilter != null && !fuelType.equalsIgnoreCase(fuelTypeFilter)) continue;

                Double quantityKl = (fuel.getLitres() != null) ? fuel.getLitres() / 1000.0 : 0;
                String key = formattedDate + "|" + fuelType;

                purchaseMap.merge(key, quantityKl, Double::sum);
            }
        }

        Set<String> allKeys = new TreeSet<>();
        allKeys.addAll(salesMap.keySet());
        allKeys.addAll(purchaseMap.keySet());

        List<DayWiseSalesAndPurchaseResponse> allTransactions = new ArrayList<>();

        for (String key : allKeys) {
            String[] parts = key.split("\\|");
            String dateStr = parts[0];
            String fuelType = parts[1];

            Double salesQty = salesMap.getOrDefault(key, 0.0);
            Double purchaseQty = purchaseMap.getOrDefault(key, 0.0);

            if (salesQty > 0) {
                allTransactions.add(new DayWiseSalesAndPurchaseResponse(
                        dateStr, fuelType, "Sale", roundToThreeDecimalPlaces(salesQty)
                ));
            }
            if (purchaseQty > 0) {
                allTransactions.add(new DayWiseSalesAndPurchaseResponse(
                        dateStr, fuelType, "Purchase", roundToThreeDecimalPlaces(purchaseQty)
                ));
            }
        }

        allTransactions.sort(Comparator.comparing(t -> LocalDate.parse(t.getDate(), outputFormatter)));
        return allTransactions;
    }


}
