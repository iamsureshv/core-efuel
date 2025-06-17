package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.input.NonFuelSaleInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.CategoryWiseNonFuelSaleResponse;
import com.efuel.response.NonFuelSaleProductDetailResponse;
import com.efuel.response.ProductTypeGroup;
import com.efuel.service.NonFuelSaleService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class NoneFuelSaleServiceImpl implements NonFuelSaleService {
    
    private final NonFuelSaleRepository nonFuelSaleRepository;
    private final ProductRepository productRepository;
    private final NonFuelStockRepository nonFuelStockRepository;
    private final UserRepository userRepository;
    private final NotificationDetailsRepository notificationDetailsRepository;
    private final UserNoticeMappingRepository userNoticeMappingRepository;

//    @Override
//    public String createNonFuelSale(List<NonFuelSaleInput> noneFuelSaleInputs) {
//        try {
//            ArrayList<NonFuelSale> nonFuelSaleList = new ArrayList<>();
//            for (NonFuelSaleInput nonFuelSaleInput : noneFuelSaleInputs){
//                if (!isAValidInput(nonFuelSaleInput)) {
//                    throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//                }
//                NonFuelSale nonFuelSale = NonFuelSale.builder()
//                        .productName(nonFuelSaleInput.getProductName())
//                        .productCategory(nonFuelSaleInput.getProductCategory())
//                        .productType(nonFuelSaleInput.getProductType())
//                        .uomQty(nonFuelSaleInput.getUomQty())
//                        .total(nonFuelSaleInput.getTotal())
//                        .paymentType(nonFuelSaleInput.getPaymentType())
//                        .petrolPumpId(nonFuelSaleInput.getPetrolPumpId())
//                        .status(EfuelConstants.PENDING)
//                        .userId(nonFuelSaleInput.getUserId())
//                        .soldDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10))
//                        .build();
//                nonFuelSaleList.add(nonFuelSale);
//            }
//            nonFuelSaleRepository.saveAll(nonFuelSaleList);
//            return EfuelConstants.NON_FUEL_SALE_CREATED_SUCCESSFULLY;
//        }catch (Exception e){
//            log.error("Error on creating non-fuel sale: {}", e.getMessage());
//            throw e;
//        }
//
//    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public String createNonFuelSale(List<NonFuelSaleInput> noneFuelSaleInputs) {
        try {
            ArrayList<NonFuelSale> nonFuelSaleList = new ArrayList<>();
            for (NonFuelSaleInput nonFuelSaleInput : noneFuelSaleInputs) {
                if (!isAValidInput(nonFuelSaleInput)) {
                    throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
                }

                Optional<NonFuelStock> optionalStock = nonFuelStockRepository.findByProductCategoryAndProductTypeAndProductNameAndPetrolPumpId(
                        nonFuelSaleInput.getProductCategory(),
                        nonFuelSaleInput.getProductType(),
                        nonFuelSaleInput.getProductName(),
                        nonFuelSaleInput.getPetrolPumpId()
                );

                if (optionalStock.isEmpty()) {
                    throw new RuntimeException("Stock not found for product: " + nonFuelSaleInput.getProductName());
                }

                NonFuelStock stock = optionalStock.get();

                // Validate available stock
                if (stock.getQuantity() < nonFuelSaleInput.getUomQty()) {
                    throw new RuntimeException("Insufficient stock for product: " + nonFuelSaleInput.getProductName());
                }

                // Reduce stock
                stock.setQuantity(stock.getQuantity() - nonFuelSaleInput.getUomQty());
                nonFuelStockRepository.save(stock); // Update stock

                // Create sale entry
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
                        .soldDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
                        .build();

                nonFuelSaleList.add(nonFuelSale);
            }
            nonFuelSaleRepository.saveAll(nonFuelSaleList);
            Integer senderUserId = noneFuelSaleInputs.get(0).getUserId();
            Integer petrolPumpId = noneFuelSaleInputs.get(0).getPetrolPumpId();
            sendNonFuelSaleNotification(senderUserId, petrolPumpId);
            return EfuelConstants.NON_FUEL_SALE_CREATED_SUCCESSFULLY;
        } catch (Exception e) {
            log.error("Error on creating non-fuel sale: {}", e.getMessage(), e);
            throw e;
        }
    }

    private void sendNonFuelSaleNotification(Integer senderUserId, Integer petrolPumpId) {
        try {
            User senderUser = userRepository.findById(senderUserId)
                    .orElseThrow(() -> new RuntimeException("Sender user not found for ID: " + senderUserId));

            int senderRoleId = senderUser.getRole().getId();

            Integer targetRoleId = null;
            if (senderRoleId == 1) {
                targetRoleId = 2;
            } else if (senderRoleId == 2) {
                targetRoleId = 3;
            } else {
                log.info("Admin created the non-fuel sale. No notification needed.");
                return;
            }

            LocalDateTime todaysDate=EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
            List<User> recipients = userRepository.findByRoleIdAndPetrolPumpId(targetRoleId, petrolPumpId,todaysDate);
            if (recipients == null || recipients.isEmpty()) {
                log.warn("No user found with role {} at petrol pump ID: {}", targetRoleId, petrolPumpId);
                return;
            }

            String title = "New Non-Fuel Sale Created";
            String body = String.format("User %s has created a non-fuel sale at Petrol Pump ID %d.",
                    senderUser.getFullName(), petrolPumpId);

            NotificationDetails notificationDetails = new NotificationDetails();
            notificationDetails.setTitle(title);
            notificationDetails.setSubject(body);
            notificationDetails.setNotificationType("NON_FUEL_SALE");
            notificationDetails.setStatus("Pending");
            notificationDetails.setPetrolPumpId(petrolPumpId);
            notificationDetails = notificationDetailsRepository.save(notificationDetails);

            log.info("Sending non-fuel sale notification to role ID: {}", targetRoleId);

            List<UserNoticeMapping> userNoticeMappings= new ArrayList<>();
            for (User recipient : recipients) {
                UserNoticeMapping mapping = new UserNoticeMapping();
                mapping.setSenderId(senderUserId);
                mapping.setReceiverId(recipient.getId());
                mapping.setNotificationId(notificationDetails.getId());
                mapping.setIsRead(false);
                userNoticeMappings.add(mapping);
            }
            userNoticeMappingRepository.saveAll(userNoticeMappings);
            List<String> deviceTokens = recipients.stream()
                    .map(User::getDeviceId)
                    .filter(Objects::nonNull)
                    .toList();

            if (deviceTokens.isEmpty()) {
                log.warn("No device tokens found for users with role {} at petrol pump ID: {}", targetRoleId, petrolPumpId);
                return;
            }

            NotificationRequestNew request = new NotificationRequestNew();
            request.setTitle(title);
            request.setBody(body);
            request.setDeviceTokens(deviceTokens);

            log.info("Sending push notification to devices: {}", deviceTokens);
            String result = PushNotificationService.sendNotificationToMultipleDevices(request);
            log.info("Push notification result: {}", result);

        } catch (Exception e) {
            log.error("Error sending non-fuel sale notification: {}", e.getMessage(), e);
        }
    }


    @Override
    public List<CategoryWiseNonFuelSaleResponse> getCategoryWiseSales(Integer userId, Integer petrolPumpId, String soldDate) {
        try {
            if (soldDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelSale> sales = nonFuelSaleRepository.getByUserIdAndSoldDate(userId, petrolPumpId, soldDate);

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


//    @Override
//    public Map<String, Object> getCategoryWiseNonFuelSaleForSale(Integer petrolPumpId, String soldDate) {
//        try {
//            if (soldDate == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            List<NonFuelSale> sales = nonFuelSaleRepository.getByPetrolPumpIdAndSoldDate(petrolPumpId, soldDate);
//            List<ProductDetails> productDetails = productRepository.getByPetrolPumpIdAndSoldDate(petrolPumpId, soldDate);
//
//            // Group by productCategory → productType
//            Map<String, Map<String, List<NonFuelSale>>> grouped = sales.stream()
//                    .collect(Collectors.groupingBy(
//                            NonFuelSale::getProductCategory,
//                            Collectors.groupingBy(NonFuelSale::getProductType)
//                    ));
//
//            Map<String, Map<String, List<ProductDetails>>> groupedd = productDetails.stream()
//                    .collect(Collectors.groupingBy(
//                            ProductDetails::getProductCategory,
//                            Collectors.groupingBy(ProductDetails::getProductType)
//                    ));
//
//            List<CategoryWiseNonFuelSaleResponse> responseList = new ArrayList<>();
//            List<NonFuelSaleProductDetailResponse> productList = new ArrayList<>();
//
//
//            for (Map.Entry<String, Map<String, List<NonFuelSale>>> categoryEntry : grouped.entrySet()) {
//                String category = categoryEntry.getKey();
//                Map<String, List<NonFuelSale>> typeMap = categoryEntry.getValue();
//
//                List<ProductTypeGroup> productTypeGroups = new ArrayList<>();
//
//                for (Map.Entry<String, List<NonFuelSale>> typeEntry : typeMap.entrySet()) {
//                    String productType = typeEntry.getKey();
//                    List<NonFuelSale> salesOfType = typeEntry.getValue();
//
//                    // Group by productName only
//                    Map<String, List<NonFuelSale>> groupedByProductName =
//                            salesOfType.stream()
//                                    .collect(Collectors.groupingBy(NonFuelSale::getProductName));
//
//
//                    for (Map.Entry<String, List<NonFuelSale>> productEntry : groupedByProductName.entrySet()) {
//                        String productName = productEntry.getKey();
//                        List<NonFuelSale> groupedSales = productEntry.getValue();
//
//                        double totalQty = groupedSales.stream().mapToDouble(NonFuelSale::getUomQty).sum();
//                        double totalAmount = groupedSales.stream().mapToDouble(NonFuelSale::getTotal).sum();
//
//                        // Just pick the first paymentType found
//                        String paymentType = groupedSales.get(0).getPaymentType();
//
//                        productList.add(new NonFuelSaleProductDetailResponse(
//                                productName,
//                                totalQty,
//                                paymentType,
//                                totalAmount
//                        ));
//                    }
//
//                    productTypeGroups.add(new ProductTypeGroup(productType, productList));
//                }
//
//                responseList.add(new CategoryWiseNonFuelSaleResponse(category, productTypeGroups));
//            }
//
//
//            for (Map.Entry<String, Map<String, List<ProductDetails>>> categoryEntry : groupedd.entrySet()) {
//                String category = categoryEntry.getKey();
//                Map<String, List<ProductDetails>> typeMap = categoryEntry.getValue();
//
//                List<ProductTypeGroup> productTypeGroups = new ArrayList<>();
//
//                for (Map.Entry<String, List<ProductDetails>> typeEntry : typeMap.entrySet()) {
//                    String productType = typeEntry.getKey();
//                    List<ProductDetails> salesOfType = typeEntry.getValue();
//
//                    // Group by productName only
//                    Map<String, List<ProductDetails>> groupedByProductName =
//                            salesOfType.stream()
//                                    .collect(Collectors.groupingBy(ProductDetails::getProductName));
//
////                    List<NonFuelSaleProductDetailResponse> productList = new ArrayList<>();
//
//                    for (Map.Entry<String, List<ProductDetails>> productEntry : groupedByProductName.entrySet()) {
//                        String productName = productEntry.getKey();
//                        List<ProductDetails> groupedSales = productEntry.getValue();
//
//                        double totalQty = groupedSales.stream().mapToDouble(ProductDetails::getUomQuantity).sum();
//                        double totalAmount = groupedSales.stream().mapToDouble(ProductDetails::getPrice).sum();
//
//                        // Just pick the first paymentType found
////                        String paymentType = groupedSales.get(0).getPaymentType();
//
//                        productList.add(new NonFuelSaleProductDetailResponse(
//                                productName,
//                                totalQty,
//                                null,
//                                totalAmount
//                        ));
//                    }
//                }
//            }
//            return Map.of(EfuelConstants.MESSAGE, "All Non fuel sale list", "Non_fuel_Sale", responseList, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//
//        } catch (Exception e) {
//            log.error("Error on getting non-fuel sale list for sale calculation: {}", e.getMessage());
//            throw e;
//        }
//    }




    @Override
    public Map<String, Object> getCategoryWiseNonFuelSaleForSale(Integer petrolPumpId, String soldDate) {
        try {
            if (soldDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelSale> sales = nonFuelSaleRepository.getByPetrolPumpIdAndSoldDate(petrolPumpId, soldDate);
            List<ProductDetails> productDetails = productRepository.getByPetrolPumpIdAndSoldDate(petrolPumpId, soldDate);

            // Group NonFuelSale: category → productType
            Map<String, Map<String, List<NonFuelSale>>> groupedSales = sales.stream()
                    .collect(Collectors.groupingBy(
                            NonFuelSale::getProductCategory,
                            Collectors.groupingBy(NonFuelSale::getProductType)
                    ));

            List<CategoryWiseNonFuelSaleResponse> responseList = new ArrayList<>();

            // To track which products are already added (avoid duplicates)
            Set<String> addedProductKeys = new HashSet<>();

            for (Map.Entry<String, Map<String, List<NonFuelSale>>> categoryEntry : groupedSales.entrySet()) {
                String category = categoryEntry.getKey();
                Map<String, List<NonFuelSale>> typeMap = categoryEntry.getValue();

                List<ProductTypeGroup> productTypeGroups = new ArrayList<>();

                for (Map.Entry<String, List<NonFuelSale>> typeEntry : typeMap.entrySet()) {
                    String productType = typeEntry.getKey();
                    List<NonFuelSale> salesOfType = typeEntry.getValue();

                    Map<String, List<NonFuelSale>> groupedByProductName =
                            salesOfType.stream()
                                    .collect(Collectors.groupingBy(NonFuelSale::getProductName));

                    List<NonFuelSaleProductDetailResponse> productList = new ArrayList<>();

                    for (Map.Entry<String, List<NonFuelSale>> productEntry : groupedByProductName.entrySet()) {
                        String productName = productEntry.getKey();
                        List<NonFuelSale> groupedSalesList = productEntry.getValue();

                        double totalQty = groupedSalesList.stream().mapToDouble(NonFuelSale::getUomQty).sum();
                        double totalAmount = groupedSalesList.stream().mapToDouble(NonFuelSale::getTotal).sum();
                        String paymentType = groupedSalesList.get(0).getPaymentType();

                        productList.add(new NonFuelSaleProductDetailResponse(
                                productName,
                                totalQty,
                                paymentType,
                                totalAmount
                        ));

                        // Track added key
                        addedProductKeys.add(category + "|" + productType + "|" + productName);
                    }

                    productTypeGroups.add(new ProductTypeGroup(productType, productList));
                }

                responseList.add(new CategoryWiseNonFuelSaleResponse(category, productTypeGroups));
            }

            // Add missing ProductDetails (not in sales)
            for (ProductDetails pd : productDetails) {
                String category = pd.getProductCategory();
                String productType = pd.getProductType();
                String productName = pd.getProductName();
                String key = category + "|" + productType + "|" + productName;

                if (!addedProductKeys.contains(key)) {
                    // Find or create category group
                    CategoryWiseNonFuelSaleResponse categoryGroup = responseList.stream()
                            .filter(c -> c.getCategory().equals(category))
                            .findFirst()
                            .orElseGet(() -> {
                                CategoryWiseNonFuelSaleResponse newCat = new CategoryWiseNonFuelSaleResponse(category, new ArrayList<>());
                                responseList.add(newCat);
                                return newCat;
                            });

                    // Find or create product type group
                    ProductTypeGroup typeGroup = categoryGroup.getProductType().stream()
                            .filter(t -> t.getProductType().equals(productType))
                            .findFirst()
                            .orElseGet(() -> {
                                ProductTypeGroup newType = new ProductTypeGroup(productType, new ArrayList<>());
                                categoryGroup.getProductType().add(newType);
                                return newType;
                            });

                    // Add the product with paymentType = null
                    typeGroup.getProduct().add(new NonFuelSaleProductDetailResponse(
                            productName,
                            pd.getUomQuantity(),
                            null,
                            pd.getPrice()
                    ));

                    addedProductKeys.add(key); // track it
                }
            }

            return Map.of(
                    EfuelConstants.MESSAGE, "All Non fuel sale list",
                    "Non_fuel_Sale", responseList,
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );

        } catch (Exception e) {
            log.error("Error on getting non-fuel sale list for sale calculation: {}", e.getMessage());
            throw e;
        }
    }


    @Override
    public Map<String, Object> getLast6MonthsNonFuelSalesSummary(Integer petrolPumpId) {
        if (petrolPumpId == null) {
            throw new IllegalArgumentException("Petrol Pump ID is required.");
        }

        // Get start of the month 5 months ago (i.e., covering 6 months including current)
        LocalDateTime sixMonthsAgo = LocalDateTime.now().minusMonths(5).withDayOfMonth(1).withHour(0).withMinute(0).withSecond(0).withNano(0);

        // Get data from both sources
        List<Object[]> nonFuelSales = nonFuelSaleRepository.fetchNonFuelSalesSummary(petrolPumpId, sixMonthsAgo);
        List<Object[]> productSales = productRepository.fetchProductDetailsSalesSummary(petrolPumpId, sixMonthsAgo);

        // Merge the results into a month-productType map
        Map<Integer, Map<String, Double>> monthlyProductMap = new HashMap<>();

        mergeData(nonFuelSales, monthlyProductMap);
        mergeData(productSales, monthlyProductMap);

        // Build final response
        List<Map<String, Object>> responseData = monthlyProductMap.entrySet().stream()
                .sorted(Map.Entry.comparingByKey()) // sort by month
                .map(entry -> {
                    int monthNumber = entry.getKey();
                    Map<String, Double> productTypeMap = entry.getValue();

                    Map<String, Object> monthData = new HashMap<>();
                    monthData.put("month", Month.of(monthNumber).getDisplayName(TextStyle.FULL, Locale.ENGLISH));

                    List<Map<String, Object>> productList = productTypeMap.entrySet().stream()
                            .map(e -> {
                                Map<String, Object> product = new HashMap<>();
                                product.put("productType", e.getKey());
                                product.put("totalAmount", e.getValue());
                                return product;
                            })
                            .collect(Collectors.toList());

                    monthData.put("product", productList);
                    return monthData;
                })
                .toList(); // Java 8 compatible

        return Map.of(
                "status", "success",
                "message", "Last 6 months non-fuel sales summary",
                "data", responseData
        );
    }

    private void mergeData(List<Object[]> dataList, Map<Integer, Map<String, Double>> targetMap) {
        for (Object[] row : dataList) {
            String productType = (String) row[0];
            Double total = row[1] != null ? ((Number) row[1]).doubleValue() : 0.0;
            Integer month = ((Number) row[2]).intValue();

            targetMap
                    .computeIfAbsent(month, k -> new HashMap<>())
                    .merge(productType, total, Double::sum);
        }
    }



    private static boolean isAValidInput(NonFuelSaleInput noneFuelSaleInput) {
        return noneFuelSaleInput != null || noneFuelSaleInput.getProductName() != null || noneFuelSaleInput.getPaymentType() != null ||
                noneFuelSaleInput.getProductType() != null || noneFuelSaleInput.getProductCategory() != null ||
                noneFuelSaleInput.getUomQty() != null || noneFuelSaleInput.getTotal() != null || noneFuelSaleInput.getUserId() != null || noneFuelSaleInput.getPetrolPumpId() != null;
    }
}

