package com.efuel.serviceimpl;

import com.efuel.exceptions.DashboardException;
import com.efuel.model.*;
import com.efuel.repository.NonFuelSaleRepository;
import com.efuel.repository.ProductRepository;
import com.efuel.repository.ProductsDetailsRepository;
import com.efuel.repository.PurchaseRepository;
import com.efuel.response.DayWiseNonFuleSalesAndPurchaseResponse;
import com.efuel.response.MonthWiseNonFuleSalesAndPurchaseResponse;
import com.efuel.response.NonFuelSalesAndPurchaseResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;
@Service
public class DashboardServiceNew {

    @Autowired
    private NonFuelSaleRepository saleRepo;

    @Autowired
    private ProductRepository productRepo;

    @Autowired
    private PurchaseRepository purchaseDetailsRepo;

    public NonFuelSalesAndPurchaseResponse getNonFuelSalesAndPurchase(
            Integer petrolPumpId, Integer year, String month,
            String productCategory, String productType, String productName) {

        try {
            // ✅ Basic Validation
            if (petrolPumpId == null || petrolPumpId <= 0) {
                throw new DashboardException("Invalid Petrol Pump ID: " + petrolPumpId);
            }
            if (year == null || year < 2000 || year > LocalDate.now().getYear() + 1) {
                throw new DashboardException("Invalid year: " + year);
            }

            DateTimeFormatter formatterSale = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            DateTimeFormatter formatterProduct = DateTimeFormatter.ofPattern("dd-MM-yyyy");

            Month targetMonth = parseMonth(month);

            // ✅ Fetch Sales (NonFuelSale)
            List<NonFuelSale> sales = saleRepo.findByPetrolPumpId(petrolPumpId).stream()
                    .filter(s -> {
                        LocalDate date = LocalDate.parse(s.getSoldDate(), formatterSale);
                        return date.getYear() == year && (targetMonth == null || date.getMonth() == targetMonth);
                    })
                    .toList();

            // ✅ Fetch Sales (ProductDetails)
            List<ProductDetails> productSales = productRepo.findByPetrolPumpId(petrolPumpId).stream()
                    .filter(p -> {
                        LocalDate date = LocalDate.parse(p.getSoldDate(), formatterProduct);
                        return date.getYear() == year && (targetMonth == null || date.getMonth() == targetMonth);
                    })
                    .toList();

            // ✅ Fetch Purchases (PurchaseDetails + Products)
            List<PurchaseDetails> purchaseDetails = purchaseDetailsRepo.findByPetrolPumpId(petrolPumpId);
            List<PurchaseProduct> purchases = purchaseDetails.stream()
                    .flatMap(pd -> pd.getProductDetails().stream()
                            .filter(pp -> {
                                LocalDate date = LocalDate.parse(pd.getInvoiceDate(), DateTimeFormatter.ofPattern("dd-MM-yyyy"));
                                return date.getYear() == year && (targetMonth == null || date.getMonth() == targetMonth);
                            })
                    ).toList();

            // ✅ Apply Product Filters
            if (productCategory != null && !"all".equalsIgnoreCase(productCategory)) {
                sales = sales.stream().filter(s -> productCategory.equalsIgnoreCase(s.getProductCategory())).toList();
                productSales = productSales.stream().filter(p -> productCategory.equalsIgnoreCase(p.getProductCategory())).toList();
                purchases = purchases.stream().filter(p -> productCategory.equalsIgnoreCase(p.getProductCategory())).toList();
            }
            if (productType != null && !"all".equalsIgnoreCase(productType)) {
                sales = sales.stream().filter(s -> productType.equalsIgnoreCase(s.getProductType())).toList();
                productSales = productSales.stream().filter(p -> productType.equalsIgnoreCase(p.getProductType())).toList();
                purchases = purchases.stream().filter(p -> productType.equalsIgnoreCase(p.getProductType())).toList();
            }
            if (productName != null && !"all".equalsIgnoreCase(productName)) {
                sales = sales.stream().filter(s -> productName.equalsIgnoreCase(s.getProductName())).toList();
                productSales = productSales.stream().filter(p -> productName.equalsIgnoreCase(p.getProductName())).toList();
                purchases = purchases.stream().filter(p -> productName.equalsIgnoreCase(p.getProductName())).toList();
            }

            // ✅ If no data found
            if (sales.isEmpty() && productSales.isEmpty() && purchases.isEmpty()) {
                throw new DashboardException("No sales or purchase data found for given filters");
            }

            // ✅ Monthly Aggregation
            Map<Integer, Double> salesByMonth = sales.stream()
                    .collect(Collectors.groupingBy(
                            s -> LocalDate.parse(s.getSoldDate(), formatterSale).getMonthValue(),
                            Collectors.summingDouble(NonFuelSale::getUomQty)
                    ));

            Map<Integer, Double> productSalesByMonth = productSales.stream()
                    .collect(Collectors.groupingBy(
                            p -> LocalDate.parse(p.getSoldDate(), formatterProduct).getMonthValue(),
                            Collectors.summingDouble(p -> p.getGivenQuantity() != null ? p.getGivenQuantity() : 0.0)
                    ));

            Map<Integer, Double> purchaseByMonth = purchases.stream()
                    .collect(Collectors.groupingBy(
                            p -> LocalDate.parse(p.getPurchaseDetails().getInvoiceDate(), DateTimeFormatter.ofPattern("dd-MM-yyyy")).getMonthValue(),
                            Collectors.summingDouble(p -> p.getUomQuantity() != null ? p.getUomQuantity() : 0.0)
                    ));

            productSalesByMonth.forEach((key, val) -> salesByMonth.merge(key, val, Double::sum));

            // ✅ Build Monthly Data
            List<MonthWiseNonFuleSalesAndPurchaseResponse> monthlyData = new ArrayList<>();
            if (targetMonth != null) {
                int monthValue = targetMonth.getValue();
                monthlyData.add(new MonthWiseNonFuleSalesAndPurchaseResponse(
                        targetMonth.getDisplayName(TextStyle.FULL, Locale.ENGLISH),
                        (productType != null ? productType : "all"),
                        (productCategory != null ? productCategory : "all"),
                        salesByMonth.getOrDefault(monthValue, 0.0),
                        purchaseByMonth.getOrDefault(monthValue, 0.0)
                ));
            } else {
                for (int m = 1; m <= 12; m++) {
                    monthlyData.add(new MonthWiseNonFuleSalesAndPurchaseResponse(
                            Month.of(m).getDisplayName(TextStyle.FULL, Locale.ENGLISH),
                            (productType != null ? productType : "all"),
                            (productCategory != null ? productCategory : "all"),
                            salesByMonth.getOrDefault(m, 0.0),
                            purchaseByMonth.getOrDefault(m, 0.0)
                    ));
                }
            }

            // ✅ Build Daily Data
            List<DayWiseNonFuleSalesAndPurchaseResponse> dailyData = new ArrayList<>();
            dailyData.addAll(
                    sales.stream().map(s -> new DayWiseNonFuleSalesAndPurchaseResponse(
                            LocalDate.parse(s.getSoldDate(), formatterSale).format(DateTimeFormatter.ofPattern("dd/MM/yyyy")),
                            s.getProductType(),
                            "Sale (Credit)",
                            s.getUomQty()
                    )).toList()
            );
            dailyData.addAll(
                    productSales.stream().map(p -> new DayWiseNonFuleSalesAndPurchaseResponse(
                            LocalDate.parse(p.getSoldDate(), formatterProduct).format(DateTimeFormatter.ofPattern("dd/MM/yyyy")),
                            p.getProductType(),
                            "Sale (GivenQuantity)",
                            p.getGivenQuantity() != null ? p.getGivenQuantity() : 0.0
                    )).toList()
            );
            dailyData.addAll(
                    purchases.stream().map(p -> new DayWiseNonFuleSalesAndPurchaseResponse(
                            LocalDate.parse(p.getPurchaseDetails().getInvoiceDate(), DateTimeFormatter.ofPattern("dd-MM-yyyy"))
                                    .format(DateTimeFormatter.ofPattern("dd/MM/yyyy")),
                            p.getProductType(),
                            "Purchase",
                            p.getUomQuantity() != null ? p.getUomQuantity() : 0.0
                    )).toList()
            );

            // ✅ Totals
            double totalSalesQty = sales.stream().mapToDouble(NonFuelSale::getUomQty).sum()
                    + productSales.stream().mapToDouble(p -> p.getGivenQuantity() != null ? p.getGivenQuantity() : 0.0).sum();
            double totalPurchaseQty = purchases.stream().mapToDouble(p -> p.getUomQuantity() != null ? p.getUomQuantity() : 0.0).sum();

            return new NonFuelSalesAndPurchaseResponse(
                    totalSalesQty,
                    totalPurchaseQty,
                    monthlyData,
                    dailyData
            );

        } catch (DashboardException ex) {
            throw ex; // handled in GlobalExceptionHandler
        } catch (Exception ex) {
            throw new DashboardException("Unexpected error while fetching dashboard data: " + ex.getMessage());
        }
    }

    private Month parseMonth(String month) {
        if (month == null || "all".equalsIgnoreCase(month)) return null;
        String normalized = month.trim().toLowerCase();
        try {
            return Month.from(DateTimeFormatter.ofPattern("MMMM", Locale.ENGLISH).parse(normalized));
        } catch (Exception e1) {
            try {
                return Month.from(DateTimeFormatter.ofPattern("MMM", Locale.ENGLISH).parse(normalized));
            } catch (Exception e2) {
                try {
                    return Month.of(Integer.parseInt(normalized));
                } catch (Exception e3) {
                    throw new DashboardException("Invalid month value: " + month);
                }
            }
        }
    }
}





