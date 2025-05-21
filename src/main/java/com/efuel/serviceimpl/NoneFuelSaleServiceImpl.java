package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.NonFuelSaleInput;
import com.efuel.model.NonFuelSale;
import com.efuel.repository.NonFuelSaleRepository;
import com.efuel.response.CategoryWiseNonFuelSaleResponse;
import com.efuel.response.NonFuelSaleProductDetailResponse;
import com.efuel.response.ProductTypeGroup;
import com.efuel.service.NonFuelSaleService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class NoneFuelSaleServiceImpl implements NonFuelSaleService {
    
    private final NonFuelSaleRepository nonFuelSaleRepository;
    
    @Override
    public String createNonFuelSale(List<NonFuelSaleInput> noneFuelSaleInputs) {
        try {
            ArrayList<NonFuelSale> nonFuelSaleList = new ArrayList<>();
            for (NonFuelSaleInput nonFuelSaleInput : noneFuelSaleInputs){
                if (!isAValidInput(nonFuelSaleInput)) {
                    throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
                }
                NonFuelSale nonFuelSale = NonFuelSale.builder()
                        .productName(nonFuelSaleInput.getProductName())
                        .productCategory(nonFuelSaleInput.getProductCategory())
                        .productType(nonFuelSaleInput.getProductType())
                        .uomQty(nonFuelSaleInput.getUomQty())
                        .total(nonFuelSaleInput.getTotal())
                        .paymentType(nonFuelSaleInput.getPaymentType())
                        .petrolPumpId(nonFuelSaleInput.getPetrolPumpId())
                        .status(EfuelConstants.PENDING)
                        .userId(nonFuelSaleInput.getUserId())
                        .soldDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10))
                        .build();
                nonFuelSaleList.add(nonFuelSale);
            }
            nonFuelSaleRepository.saveAll(nonFuelSaleList);
            return EfuelConstants.NON_FUEL_SALE_CREATED_SUCCESSFULLY;
        }catch (Exception e){
            log.error("Error on creating non-fuel sale: {}", e.getMessage());
            throw e;
        }
        
    }

    @Override
    public List<CategoryWiseNonFuelSaleResponse> getCategoryWiseSales(Integer userId, Integer petrolPumpId, String soldDate) {
        try {
            if (soldDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelSale> sales = nonFuelSaleRepository.getByUserIdAndSoldDate(userId, petrolPumpId, soldDate);

            // Group by productCategory → then by productType
            Map<String, Map<String, List<NonFuelSale>>> grouped = sales.stream()
                    .collect(Collectors.groupingBy(
                            NonFuelSale::getProductCategory,
                            Collectors.groupingBy(NonFuelSale::getProductType)
                    ));

            List<CategoryWiseNonFuelSaleResponse> responseList = new ArrayList<>();

            for (Map.Entry<String, Map<String, List<NonFuelSale>>> categoryEntry : grouped.entrySet()) {
                String category = categoryEntry.getKey();
                Map<String, List<NonFuelSale>> typeMap = categoryEntry.getValue();

                List<ProductTypeGroup> productTypeGroups = new ArrayList<>();

                for (Map.Entry<String, List<NonFuelSale>> typeEntry : typeMap.entrySet()) {
                    String productType = typeEntry.getKey();
                    List<NonFuelSaleProductDetailResponse> productList = typeEntry.getValue().stream()
                            .map(sale -> new NonFuelSaleProductDetailResponse(
                                    sale.getProductName(),
                    //                getDescriptionForProduct(sale.getProductName()), // dynamic
                                    sale.getUomQty(),
                                    sale.getPaymentType(),
                                    sale.getTotal()
                            ))
                            .collect(Collectors.toList());

                    productTypeGroups.add(new ProductTypeGroup(productType, productList));
                }

                responseList.add(new CategoryWiseNonFuelSaleResponse(category, productTypeGroups));
            }

            return responseList;

        } catch (Exception e) {
            log.error("Error on getting non-fuel sale list: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getMonthYearWithDates(Integer userId) {
        try {
            if (userId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            // Fetch sold dates
            Set<String> dates = nonFuelSaleRepository.getAllSoldDate(userId);

            if (dates == null || dates.isEmpty()) {
                return Map.of(EfuelConstants.MESSAGE, "No data found");
            }

            return EfuelUtil.buildMonthDateList(dates);

        } catch (Exception e) {
            log.error("Error on getting non-fuel sold list: {}", e.getMessage(), e);
            throw e;
        }
    }


    @Override
    public Map<String, Object> editQuantity(List<NonFuelSaleInput> nonFuelSaleInputs) {
        try {
            if (nonFuelSaleInputs == null || nonFuelSaleInputs.isEmpty()) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<String> messages = new ArrayList<>();

            for (NonFuelSaleInput input : nonFuelSaleInputs) {
                List<NonFuelSale> sales = nonFuelSaleRepository
                        .findBySoldDateAndProductTypeAndProductNameAndPetrolPumpId(
                                input.getSoldDate(), input.getProductType(), input.getProductName(), input.getPetrolPumpId());

                if (CollectionUtils.isEmpty(sales)) {
                    messages.add(String.format("No sale found for %s (%s)", input.getProductName(), input.getProductType()));
                    continue;
                }

                double totalQty = sales.stream().mapToDouble(NonFuelSale::getUomQty).sum();
                double totalAmt = sales.stream().mapToDouble(NonFuelSale::getTotal).sum();

                if (input.getQuantity() > totalQty) {
                    double pricePerUnit = totalAmt / totalQty;
                    double addedQty = input.getQuantity() - totalQty;

                    NonFuelSale saleToUpdate = sales.get(0);
                    double updatedQty = saleToUpdate.getUomQty() + addedQty;
                    saleToUpdate.setUomQty(updatedQty);
                    saleToUpdate.setTotal(updatedQty * pricePerUnit);

                    nonFuelSaleRepository.save(saleToUpdate);

                    messages.add(String.format("Updated %s (%s): Qty changed to %.2f", input.getProductName(), input.getProductType(), updatedQty));
                } else {
                    messages.add(String.format("Skipped %s (%s): New quantity (%.2f) must be greater than existing (%.2f)",
                            input.getProductName(), input.getProductType(), input.getQuantity(), totalQty));
                }
            }

            return Map.of(
                    EfuelConstants.MESSAGE, String.join("; ", messages),
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );

        } catch (Exception e) {
            log.error("Error editing non-fuel sale quantities: {}", e.getMessage());
            throw e;
        }
    }


    @Override
    public Map<String, Object> getCategoryWiseNonFuelSaleForSale(Integer petrolPumpId, String soldDate) {
        try {
            if (soldDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelSale> sales = nonFuelSaleRepository.getByPetrolPumpIdAndSoldDate(petrolPumpId, soldDate);

            // Group by productCategory → productType
            Map<String, Map<String, List<NonFuelSale>>> grouped = sales.stream()
                    .collect(Collectors.groupingBy(
                            NonFuelSale::getProductCategory,
                            Collectors.groupingBy(NonFuelSale::getProductType)
                    ));

            List<CategoryWiseNonFuelSaleResponse> responseList = new ArrayList<>();

            for (Map.Entry<String, Map<String, List<NonFuelSale>>> categoryEntry : grouped.entrySet()) {
                String category = categoryEntry.getKey();
                Map<String, List<NonFuelSale>> typeMap = categoryEntry.getValue();

                List<ProductTypeGroup> productTypeGroups = new ArrayList<>();

                for (Map.Entry<String, List<NonFuelSale>> typeEntry : typeMap.entrySet()) {
                    String productType = typeEntry.getKey();
                    List<NonFuelSale> salesOfType = typeEntry.getValue();

                    // Group by productName only
                    Map<String, List<NonFuelSale>> groupedByProductName =
                            salesOfType.stream()
                                    .collect(Collectors.groupingBy(NonFuelSale::getProductName));

                    List<NonFuelSaleProductDetailResponse> productList = new ArrayList<>();

                    for (Map.Entry<String, List<NonFuelSale>> productEntry : groupedByProductName.entrySet()) {
                        String productName = productEntry.getKey();
                        List<NonFuelSale> groupedSales = productEntry.getValue();

                        double totalQty = groupedSales.stream().mapToDouble(NonFuelSale::getUomQty).sum();
                        double totalAmount = groupedSales.stream().mapToDouble(NonFuelSale::getTotal).sum();

                        // Just pick the first paymentType found
                        String paymentType = groupedSales.get(0).getPaymentType();

                        productList.add(new NonFuelSaleProductDetailResponse(
                                productName,
                                totalQty,
                                paymentType,
                                totalAmount
                        ));
                    }

                    productTypeGroups.add(new ProductTypeGroup(productType, productList));
                }

                responseList.add(new CategoryWiseNonFuelSaleResponse(category, productTypeGroups));
            }

            return Map.of(EfuelConstants.MESSAGE, "All Non fuel sale list", "Non_fuel_Sale", responseList, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

        } catch (Exception e) {
            log.error("Error on getting non-fuel sale list: {}", e.getMessage());
            throw e;
        }
    }


    private static boolean isAValidInput(NonFuelSaleInput noneFuelSaleInput) {
        return noneFuelSaleInput != null || noneFuelSaleInput.getProductName() != null || noneFuelSaleInput.getPaymentType() != null ||
                noneFuelSaleInput.getProductType() != null || noneFuelSaleInput.getProductCategory() != null ||
                noneFuelSaleInput.getUomQty() != null || noneFuelSaleInput.getTotal() != null || noneFuelSaleInput.getUserId() != null || noneFuelSaleInput.getPetrolPumpId() != null;
    }
}

