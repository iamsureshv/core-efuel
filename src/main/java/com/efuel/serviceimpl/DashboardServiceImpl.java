package com.efuel.serviceimpl;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.model.Nozzle;
import com.efuel.model.PurchaseDetails;
import com.efuel.model.PurchaseProduct;
import com.efuel.model.Sale;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.DashboardService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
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

        return new SaleAndPurchaseResponse(
                type,
                totalSale,
                totalPurchase,
                prepareMonthlyData(petrolPumpId, type),
                prepareDailyTransactions(petrolPumpId, type)
        );
    }


    private List<MonthWiseSalesAndPurchaseResponse> prepareMonthlyData(Integer petrolPumpId, String type) {
        List<Object[]> salesData = type.equalsIgnoreCase("Fuel")
                ? nozzleReadingRepository.getMonthWiseSales(petrolPumpId, type)
                : nonFuelSaleRepository.getMonthWiseNonFuelSalesQuantity(petrolPumpId);

        List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId, type);

        Map<String, Double> salesMap = salesData.stream()
                .collect(Collectors.toMap(
                        data -> (String) data[0],
                        data -> data[1] != null ? ((Double) data[1]) / 1000 : 0.0,
                        Double::sum
                ));

        Map<String, Double> purchaseMap = purchaseData.stream()
                .collect(Collectors.toMap(
                        data -> (String) data[0],
                        data -> data[1] != null ? ((Double) data[1]) / 1000 : 0.0,
                        Double::sum
                ));

        Set<String> allMonths = new TreeSet<>(salesMap.keySet());
        allMonths.addAll(purchaseMap.keySet());

        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("MMMM");

        List<MonthWiseSalesAndPurchaseResponse> monthlyResponses = new ArrayList<>();
        for (String month : allMonths) {
            YearMonth yearMonth = YearMonth.parse(month, DateTimeFormatter.ofPattern("yyyy-MM"));
            String formattedMonth = yearMonth.format(outputFormatter);

            monthlyResponses.add(new MonthWiseSalesAndPurchaseResponse(
                    formattedMonth,
                    salesMap.getOrDefault(month, 0.0),
                    purchaseMap.getOrDefault(month, 0.0)
            ));
        }

        return monthlyResponses;
    }


    private List<DayWiseSalesAndPurchaseResponse> prepareDailyTransactions(Integer petrolPumpId, String type) {
        String date = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10);


        System.out.println(date);
        List<Object[]> salesRecords = type.equalsIgnoreCase("Fuel")
                ? nozzleReadingRepository.getFuelSalesAmountAndNozzleId(petrolPumpId, date)
                : nonFuelSaleRepository.getNonFuelSalesQuantityByDate(petrolPumpId, date);

        List<PurchaseDetails> purchases = purchaseRepository.findAllByPetrolPumpIdAndType(petrolPumpId, type);

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        List<DayWiseSalesAndPurchaseResponse> allTransactions = new ArrayList<>();

        for (Object[] record : salesRecords) {
            Number amount = (Number) record[0];
            double saleAmount = amount != null ? amount.doubleValue() : 0.0;

            allTransactions.add(new DayWiseSalesAndPurchaseResponse(
                    date,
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
            List<PaymentDashboardResponse> paymentDashboardResponses = paymentRepository.findPaymentsByPetrolPumpId(petrolPumpId);
            response.setPaymentDashboardResponses(paymentDashboardResponses);
        } else if ("credit".equalsIgnoreCase(action)) {
            List<CreditDashboardResponse> creditResponses = creditAmountRepository.findCreditsByPetrolPumpId(petrolPumpId);
            response.setCreditResponses(creditResponses);
        } else {
            throw new IllegalArgumentException("Invalid action type. Use 'payment' or 'credit'.");
        }

        return response;
    }

}
