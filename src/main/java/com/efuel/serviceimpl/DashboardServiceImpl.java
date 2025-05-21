package com.efuel.serviceimpl;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.model.Nozzle;
import com.efuel.model.PurchaseDetails;
import com.efuel.model.Sale;
import com.efuel.repository.*;
import com.efuel.response.DayWiseSalesAndPurchaseResponse;
import com.efuel.response.FuelSaleResponse;
import com.efuel.response.MonthWiseSalesAndPurchaseResponse;
import com.efuel.response.SaleAndPurchaseResponse;
import com.efuel.service.DashboardService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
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

    private final PurchaseRepository purchaseRepository;

    @Override
    public SaleAndPurchaseResponse getSalesAndPurchaseDashboard(Integer petrolPumpId, String type,String fuelType) {

        String date = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString(6);

        Double totalPurchase = Optional.ofNullable(purchaseRepository.getTotalPurchase(petrolPumpId, 5))
                .orElse(0.0) * 1000;

        double nonFuelQty = Optional.ofNullable(nonFuelSaleRepository
                .getNonFuelQty(petrolPumpId, date)).orElse(0.0);

        List<Object[]> fuelSales = nozzleReadingRepository.getFuelSalesAmountAndNozzleId(petrolPumpId, date);

        List<FuelSaleResponse> fuelSaleResponses = new ArrayList<>();
        AtomicReference<Double> totalFuelQty = new AtomicReference<>(0.0);
        if (fuelSales != null && !fuelSales.isEmpty()) {
            fuelSaleResponses = fuelSales.stream()
                    .map(row -> {
                        Double saleAmount = (Double) row[0];
                        Integer nozzleId = (Integer) row[1];

                        Nozzle nozzle = nozzleRepository.findById(nozzleId).orElse(null);
                        if (nozzle == null) {
                            System.out.println("Nozzle not found for ID: " + nozzleId);
                            return null;
                        }

                        String fuelType1 = nozzle.getFuelType();
                        List<String> priceList = fuelDetailsTableRepository.findLatestPriceByFuelType(fuelType1, petrolPumpId);
                        String priceStr = (priceList != null && !priceList.isEmpty()) ? priceList.get(0) : null;
                        Double fuelPrice = (priceStr != null) ? Double.parseDouble(priceStr) : null;

                        if (fuelPrice == null || fuelPrice <= 0) {
                            System.out.println("Invalid or missing price for fuel type: " + fuelType1);
                            return null;
                        }

                        double quantity = saleAmount / fuelPrice;

                        totalFuelQty.updateAndGet(v -> v + quantity);

                        FuelSaleResponse response = new FuelSaleResponse();
                        response.setFuelType(fuelType1);
                        response.setSalesAmount(saleAmount);
                        response.setQuantity(quantity);

                        return response;
                    })
                    .filter(Objects::nonNull)
                    .distinct()
                    .collect(Collectors.toList());
        }

        double totalSale = totalFuelQty.get() + nonFuelQty;
        return new SaleAndPurchaseResponse(
                type,
                totalSale,
                totalPurchase
        );
    }


//    private List<MonthWiseSalesAndPurchaseResponse> prepareMonthlyData(Integer petrolPumpId, String type) {
//        List<Object[]> salesData = saleRepository.getMonthWiseSales(petrolPumpId, type);
//        List<Object[]> purchaseData = purchaseRepository.getMonthWisePurchase(petrolPumpId, type);
//
//        Map<String, Double> salesMap = salesData.stream()
//                .collect(Collectors.toMap(
//                        data -> (String) data[0],
//                        data -> ((Double) data[1]) / 1000
//                ));
//
//        Map<String, Double> purchaseMap = purchaseData.stream()
//                .collect(Collectors.toMap(
//                        data -> (String) data[0],
//                        data -> ((Double) data[1]) / 1000
//                ));
//
//        Set<String> allMonths = new TreeSet<>(salesMap.keySet());
//        allMonths.addAll(purchaseMap.keySet());
//
//        List<MonthWiseSalesAndPurchaseResponse> response = new ArrayList<>();
//        for (String month : allMonths) {
//            response.add(new MonthWiseSalesAndPurchaseResponse(
//                    month,
//                    salesMap.getOrDefault(month, 0.0),
//                    purchaseMap.getOrDefault(month, 0.0)
//            ));
//        }
//
//        return response;
//    }

//    private List<DayWiseSalesAndPurchaseResponse> prepareDailyTransactions(Integer petrolPumpId, String type) {
//        List<Sale> sales = saleRepository.findAllByPetrolPumpIdAndType(petrolPumpId, type);
//        List<PurchaseDetails> purchases = purchaseRepository.findAllByPetrolPumpIdAndType(petrolPumpId, type);
//
//        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//        List<DayWiseSalesAndPurchaseResponse> allTransactions = new ArrayList<>();
//
//        for (Sale sale : sales) {
//            allTransactions.add(new DayWiseSalesAndPurchaseResponse(
//                    sale.getCreatedTime().format(formatter),
//                    "Sales",
//                    sale.getQuantity() / 1000
//            ));
//        }
//
//        for (PurchaseDetails purchase : purchases) {
//            allTransactions.add(new DayWiseSalesAndPurchaseResponse(
//                    purchase.getCreatedTime().format(formatter),
//                    "Purchase",
//                    purchase.get / 1000
//            ));
//        }
//
//        allTransactions.sort(Comparator.comparing(t -> LocalDate.parse(t.getDate(), formatter)));
//        return allTransactions;
//    }

}
