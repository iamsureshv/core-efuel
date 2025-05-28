package com.efuel.serviceimpl;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.constants.EfuelConstants;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.DashboardService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.concurrent.atomic.AtomicReference;
import java.util.stream.Collectors;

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

    @Override
    public SaleAndPurchaseResponse getSalesAndPurchaseDashboard(Integer petrolPumpId, String type, String fuelType) {
        String date = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10);
        System.out.println(date);
        int currentMonth = LocalDate.now().getMonthValue();

        Double totalPurchase = Optional.ofNullable(
                        purchaseRepository.getTotalPurchase(petrolPumpId, currentMonth))
                .orElse(0.0) / 1000;

        double nonFuelQty = type.equalsIgnoreCase("Fuel") ? 0.0 :
                Optional.ofNullable(nonFuelSaleRepository.getNonFuelQty(petrolPumpId, date)).orElse(0.0);

        List<Object[]> fuelSales = type.equalsIgnoreCase("Fuel")
                ? nozzleReadingRepository.getFuelSalesAmountAndNozzleId(petrolPumpId, date)
                : List.of();

        List<FuelSaleResponse> fuelSaleResponses = new ArrayList<>();
        AtomicReference<Double> totalFuelQty = new AtomicReference<>(0.0);

        if (type.equalsIgnoreCase("Fuel") && fuelSales != null && !fuelSales.isEmpty()) {
            fuelSaleResponses = fuelSales.stream()
                    .map(row -> {
                        Double saleAmount = (Double) row[0];
                        Integer nozzleId = (Integer) row[1];

                        Nozzle nozzle = nozzleRepository.findById(nozzleId).orElse(null);
                        if (nozzle == null) return null;

                        String fuelType1 = nozzle.getFuelType();
                        List<String> priceList = fuelDetailsTableRepository.findLatestPriceByFuelType(fuelType1, petrolPumpId);
                        String priceStr = (priceList != null && !priceList.isEmpty()) ? priceList.get(0) : null;
                        Double fuelPrice = (priceStr != null) ? Double.parseDouble(priceStr) : null;

                        if (fuelPrice == null || fuelPrice <= 0) return null;

                        double quantity = saleAmount / fuelPrice;
                        totalFuelQty.updateAndGet(v -> v + quantity);

                        return new FuelSaleResponse(fuelType1, saleAmount, quantity);
                    })
                    .filter(Objects::nonNull)
                    .distinct()
                    .toList();
        }

        double totalSale = type.equalsIgnoreCase("Fuel") ? totalFuelQty.get() / 1000 : nonFuelQty / 1000;
        totalSale = roundToThreeDecimalPlaces(totalSale);
        return new SaleAndPurchaseResponse(
                type,
                totalSale,
                totalPurchase,
                prepareMonthlyData(petrolPumpId, type),
                prepareDailyTransactions(petrolPumpId, type)
        );
    }


    private double roundToThreeDecimalPlaces(double value) {
        return Math.round(value * 1000.0) / 1000.0;
    }

    private List<MonthWiseSalesAndPurchaseResponse> prepareMonthlyData(Integer petrolPumpId, String type) {
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");

        if (type.equalsIgnoreCase("Fuel")) {
            List<Object[]> salesData = nozzleReadingRepository.getMonthWiseSalesGroupedByFuelType(petrolPumpId);
            List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId,type);

            Map<String, Double> salesMap = salesData.stream()
                    .collect(Collectors.toMap(
                            data -> data[0] + "|" + data[1],
                            data -> data[2] != null ? ((Double) data[2]) / 1000 : 0.0
                    ));

            Map<String, Double> purchaseMap = purchaseData.stream()
                    .collect(Collectors.toMap(
                            data -> data[0] + "|" + data[1],
                            data -> data[2] != null ? ((Double) data[2]) / 1000 : 0.0
                    ));

            Set<String> keys = new TreeSet<>();
            keys.addAll(salesMap.keySet());
            keys.addAll(purchaseMap.keySet());

            List<MonthWiseSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();

            for (String key : keys) {
                String[] parts = key.split("\\|");
                String monthStr = parts[0];
                String fuelTypeStr = parts[1];

                YearMonth yearMonth = YearMonth.parse(monthStr, DateTimeFormatter.ofPattern("yyyy-MM"));
                String formattedMonth = yearMonth.format(outputFormatter);

                double saleQty = salesMap.getOrDefault(key, 0.0);
                double purchaseQty = purchaseMap.getOrDefault(key, 0.0);

                monthlyResponses.add(new MonthWiseSalesAndPurchaseResponse(
                        formattedMonth, fuelTypeStr, saleQty, purchaseQty
                ));
            }

            return monthlyResponses;
        } else {
            List<Object[]> salesData = nonFuelSaleRepository.getMonthWiseNonFuelSalesQuantity(petrolPumpId);
            List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId, type);

            Map<String, Double> salesMap = salesData.stream()
                    .collect(Collectors.toMap(
                            data -> (String) data[0],
                            data -> data[1] != null ? ((Double) data[1]) / 1000 : 0.0
                    ));

            Map<String, Double> purchaseMap = purchaseData.stream()
                    .collect(Collectors.toMap(
                            data -> (String) data[0],
                            data -> data[1] != null ? ((Double) data[1]) / 1000 : 0.0
                    ));

            Set<String> allMonths = new TreeSet<>(salesMap.keySet());
            allMonths.addAll(purchaseMap.keySet());

            List<MonthWiseSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();
            for (String month : allMonths) {
                YearMonth yearMonth = YearMonth.parse(month, DateTimeFormatter.ofPattern("yyyy-MM"));
                String formattedMonth = yearMonth.format(outputFormatter);

                monthlyResponses.add(new MonthWiseSalesAndPurchaseResponse(
                        formattedMonth,
                        type,
                        salesMap.getOrDefault(month, 0.0),
                        purchaseMap.getOrDefault(month, 0.0)
                ));
            }

            return monthlyResponses;
        }
    }



    private List<DayWiseSalesAndPurchaseResponse> prepareDailyTransactions(Integer petrolPumpId, String type) {
        String date = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0, 10);

        System.out.println(date);
        List<Object[]> salesRecords = type.equalsIgnoreCase("Fuel")
                ? nozzleReadingRepository.getFuelSalesAmountAndNozzleId(petrolPumpId, date)
                : nonFuelSaleRepository.getNonFuelSalesQuantityByDate(petrolPumpId, date);

        List<PurchaseDetails> purchases = purchaseRepository.findAllByPetrolPumpIdAndType(petrolPumpId, type);

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        List<DayWiseSalesAndPurchaseResponse> allTransactions = new ArrayList<>();

        for (Object[] record : salesRecords) {
            String saleDate;
            double saleAmount;

            if (type.equalsIgnoreCase("Fuel")) {
                Number amount = (Number) record[0];
                saleDate = date;
                saleAmount = amount != null ? amount.doubleValue() : 0.0;
            } else {
                String rawSaleDate = (String) record[0];
                saleDate = rawSaleDate.replace('/', '-');
                Number amount = (Number) record[1];
                saleAmount = amount != null ? amount.doubleValue() : 0.0;
            }

            allTransactions.add(new DayWiseSalesAndPurchaseResponse(
                    saleDate,
                    "Sales",
                    saleAmount / 1000
            ));
        }

        for (PurchaseDetails purchase : purchases) {
            for (PurchaseProduct product : purchase.getProductDetails()) {
                allTransactions.add(new DayWiseSalesAndPurchaseResponse(
                        purchase.getCreatedTime().format(formatter),
                        "Purchase",
                        product.getUomQuantity() / 1000
                ));
            }
        }
        allTransactions.sort(Comparator.comparing(t -> LocalDate.parse(t.getDate(), formatter)));

        return allTransactions;
    }

    @Override
    public CreditAndPaymentResponse getCreditAndPayment(Integer petrolPumpId, String action) {
        CreditAndPaymentResponse response = new CreditAndPaymentResponse();

        if ("payment".equalsIgnoreCase(action)) {
            List<PaymentDashboardResponse> paymentDashboardResponses =
                    paymentRepository.findPaymentsByPetrolPumpId(petrolPumpId);
            response.setPaymentDashboardResponses(paymentDashboardResponses);
        } else {
            List<CreditDashboardResponse> creditResponses =
                    creditAmountRepository.findCreditsByPetrolPumpId(petrolPumpId);
            response.setCreditResponses(creditResponses);
        }

        return response;
    }


    @Override
    public Map<String, Object> getLastSixMonthsProfitLossData(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            // Step 1: Fetch available monthYears from DB
            List<String> existingMonthYears = profitLossRepository.findMonthYearsByPetrolPumpId(petrolPumpId);

            // Step 2: Generate last 6 month strings (latest first)
            List<String> finalMonthList = new ArrayList<>();
            YearMonth currentMonth = YearMonth.now();
            int count = 0;
            for (int i = 0; i < 12 && count < 6; i++) {
                YearMonth target = currentMonth.minusMonths(i);
                String formatted = target.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + target.getYear();
                finalMonthList.add(formatted);
                count++;
            }
            Collections.reverse(finalMonthList);

            // Step 3: Fetch ProfitLoss data by available months
            List<ProfitLoss> profitLossList = profitLossRepository.findByPetrolPumpIdAndMonthYearIn(petrolPumpId, finalMonthList);

            // Step 4: Map <monthYear, ProfitLoss>
            Map<String, ProfitLoss> profitLossMap = profitLossList.stream()
                    .collect(Collectors.toMap(ProfitLoss::getMonthYear, pl -> pl));

            // Step 5: Build response in requested format
            List<Map<String, Object>> profitLossData = new ArrayList<>();

            for (String month : finalMonthList) {
                Map<String, Object> innerMap = new LinkedHashMap<>();
                Map<String, Object> monthData = new LinkedHashMap<>();

                monthData.put("month", month);

                if (profitLossMap.containsKey(month)) {
                    ProfitLoss pl = profitLossMap.get(month);
                    monthData.put("profitLossData", Map.of(
                            "dealerMargin", pl.getDealerMargin(),
                            "totalFuelRevenue", pl.getTotalFuelRevenue(),
                            "totalExpense", pl.getTotalExpense(),
                            "miscellaneous", pl.getMiscellaneous(),
                            "profitLoss", pl.getProfitAndLoss()
                    ));
                } else {
                    monthData.put("profitLossData", null);
                }

                innerMap.put("monthYear", monthData);
                profitLossData.add(innerMap);
            }
            return Map.of(EfuelConstants.MESSAGE,"Last six month profit loss data", "profitLossData", profitLossData, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (RuntimeException e) {
            log.error("Error on getting last six mont profit loss data: {}", e.getMessage());
            throw e;
        }

    }

}
