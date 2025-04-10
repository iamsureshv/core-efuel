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
import org.springframework.stereotype.Service;

import java.time.LocalDate;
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
                if (isAValidInput(nonFuelSaleInput)) {
                    throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
                }
                NonFuelSale nonFuelSale = NonFuelSale.builder()
                        .productName(nonFuelSaleInput.getProductName())
                        .productCategory(nonFuelSaleInput.getProductCategory())
                        .productType(nonFuelSaleInput.getProductType())
                        .uomQty(nonFuelSaleInput.getUomQty())
                        .total(nonFuelSaleInput.getTotal())
                        .paymentType(nonFuelSaleInput.getPaymentType())
                        .status(EfuelConstants.PENDING)
                        .userId(nonFuelSaleInput.getUserId())
                        .soldDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
                        .build();
                nonFuelSaleList.add(nonFuelSale);
            }
            nonFuelSaleRepository.saveAll(nonFuelSaleList);
            return EfuelConstants.NON_FUEL_SALE_CREATED_SUCCESSFULLY;
        }catch (Exception e){
            log.error("error on creating non-fuel sale: {}", e.getMessage());
            throw e;
        }
        
    }

//    public List<CategoryWiseNonFuelSaleResponse> getCategoryWiseSales(Integer userId, String soldDate) {
//        try {
//            if (userId == null && soldDate == null){
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//            List<NonFuelSale> sales = nonFuelSaleRepository.getByUserIdAndSoldDate(userId, soldDate);
//
//            Map<String, List<NonFuelSaleItemResponse>> groupedMap = sales.stream()
//                    .collect(Collectors.groupingBy(
//                            NonFuelSale::getProductCategory,
//                            Collectors.mapping(sale -> new NonFuelSaleItemResponse(
//                                    sale.getProductType(),
//                                    sale.getUomQty(),
//                                    sale.getPaymentType(),
//                                    sale.getTotal()
//                            ), Collectors.toList())
//                    ));
//
//            return groupedMap.entrySet().stream()
//                    .map(entry -> new CategoryWiseNonFuelSaleResponse(entry.getKey(), entry.getValue()))
//                    .collect(Collectors.toList());
//        } catch (Exception e) {
//            log.error("error on getting non-fuel sale list: {}", e.getMessage());
//            throw e;
//        }


    public List<CategoryWiseNonFuelSaleResponse> getCategoryWiseSales(Integer userId, String soldDate) {
        try {
            if (userId == null || soldDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelSale> sales = nonFuelSaleRepository.getByUserIdAndSoldDate(userId, soldDate);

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
//                                    getDescriptionForProduct(sale.getProductName()), // dynamic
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


    public Map<String, Object> getMonthYearWithDates(Integer userId) {

        try {
            if (userId == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Set<String> dates = nonFuelSaleRepository.getAllSoldDate(userId);

            // Convert date strings to LocalDate
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            List<LocalDate> sortedDates = dates.stream()
                    .map(dateStr -> LocalDate.parse(dateStr, formatter))
                    .sorted()
                    .toList();

            // Get month and year from the first date
            LocalDate referenceDate = sortedDates.get(0);
            String monthYear = referenceDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH)
                    + " " + referenceDate.getYear();

            // Build date_list as List<Map<String, String>>
            List<Map<String, String>> dateList = sortedDates.stream()
                    .map(d -> {
                        Map<String, String> m = new HashMap<>();
                        m.put("date", d.format(formatter)); // format as "dd-MM-yyyy"
                        return m;
                    })
                    .collect(Collectors.toList());

            // Build response
            Map<String, Object> response = new HashMap<>();
            response.put("month", monthYear);
            response.put("date_list", dateList);

            return response;
        } catch (Exception e) {
            log.error("error on getting non-fuel sold list: {}", e.getMessage());
            throw e;
        }
    }


    private static boolean isAValidInput(NonFuelSaleInput noneFuelSaleInput) {
        return noneFuelSaleInput == null || noneFuelSaleInput.getProductName() == null || noneFuelSaleInput.getPaymentType() == null ||
                noneFuelSaleInput.getProductType() == null || noneFuelSaleInput.getProductCategory() == null ||
                noneFuelSaleInput.getUomQty() == null || noneFuelSaleInput.getTotal() == null || noneFuelSaleInput.getUserId() == null;
    }
}
