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
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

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


    @Override
    @Transactional
    public String uploadNonFuelSaleExcel(MultipartFile file, Integer petrolPumpId) throws Exception {
        List<NonFuelSaleInput> saleInputs = new ArrayList<>();
        DataFormatter formatter = new DataFormatter();
        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

        try (XSSFWorkbook workbook = new XSSFWorkbook(file.getInputStream())) {
            XSSFSheet sheet = workbook.getSheet("NonFuelSales");
            if (sheet == null) throw new RuntimeException("Sheet 'NonFuelSales' not found");

            for (int i = 1; i <= sheet.getLastRowNum(); i++) { // Skip header row
                final Integer rowNum = i + 1;
                Row row = sheet.getRow(i);
                if (row == null) continue;

                NonFuelSaleInput input = new NonFuelSaleInput();

                /// 🗓️ Column 0 → Sold Date (dd-MM-yyyy in Excel)
                Cell dateCell = row.getCell(0);
                LocalDate localDate = null;

                if (dateCell != null) {
                    if (dateCell.getCellType() == CellType.NUMERIC && DateUtil.isCellDateFormatted(dateCell)) {
                        // ✅ Proper Excel date cell
                        localDate = dateCell.getLocalDateTimeCellValue().toLocalDate();
                    } else {
                        // ✅ Text date like "04-01-2025" or "4/1/25"
                        String dateStr = formatter.formatCellValue(dateCell);
                        if (dateStr != null && !dateStr.isEmpty()) {
                            dateStr = dateStr.trim().replace('/', '-');
                            // Try multiple patterns to be safe
                            DateTimeFormatter[] supportedFormats = new DateTimeFormatter[]{
                                    DateTimeFormatter.ofPattern("dd-MM-yyyy"),
                                    DateTimeFormatter.ofPattern("d-M-yyyy"),
                                    DateTimeFormatter.ofPattern("d-M-yy")
                            };
                            for (DateTimeFormatter fmt : supportedFormats) {
                                try {
                                    localDate = LocalDate.parse(dateStr, fmt);
                                    break;
                                } catch (Exception ignored) {}
                            }
                        }
                    }
                }

                if (localDate == null) {
                    throw new RuntimeException("Invalid or missing date at row " + rowNum);
                }

                LocalDateTime fullDateTime = localDate.atTime(LocalTime.now());
                input.setSoldDate(fullDateTime.format(outputFormatter));

                // Column mappings (match Excel header order)
                input.setProductCategory(formatter.formatCellValue(row.getCell(1)));
                input.setProductType(formatter.formatCellValue(row.getCell(2)));
                input.setProductName(formatter.formatCellValue(row.getCell(3)));
                input.setUomQty(parseDoubleSafe(formatter.formatCellValue(row.getCell(4))));
                input.setPaymentType(formatter.formatCellValue(row.getCell(5)));
                input.setTotal(parseDoubleSafe(formatter.formatCellValue(row.getCell(6))));
                String email = formatter.formatCellValue(row.getCell(7));
                if (email == null || email.isEmpty()) {
                    throw new RuntimeException("User email is required at row " + (i + 1));
                }
                User user = userRepository.findByEmailId(email).orElseThrow(() -> new RuntimeException("User not found for email: " + email + " at row " + rowNum));
                input.setUserId(user.getId());
                input.setPetrolPumpId(petrolPumpId);

                saleInputs.add(input);
            }
        }

        if (saleInputs.isEmpty()) {
            throw new RuntimeException("No data found in Excel file.");
        }

        // Save without validation checks (for bulk historic data)
        saveNonFuelSaleFromExcel(saleInputs);

        return "Non-Fuel Sales data uploaded successfully.";
    }


    @Transactional(rollbackOn = Exception.class)
    public String saveNonFuelSaleFromExcel(List<NonFuelSaleInput> nonFuelSaleInputs) {
        try {
            List<NonFuelSale> nonFuelSaleList = new ArrayList<>();

            for (NonFuelSaleInput input : nonFuelSaleInputs) {
                if (input.getProductCategory() == null || input.getProductName() == null ||
                        input.getUomQty() == null || input.getPaymentType() == null ||
                        input.getTotal() == null || input.getPetrolPumpId() == null) {
                    throw new RuntimeException("Missing required fields for product: " + input.getProductName());
                }

                NonFuelSale sale = NonFuelSale.builder()
                        .productCategory(input.getProductCategory())
                        .productType(input.getProductType())
                        .productName(input.getProductName())
                        .uomQty(input.getUomQty())
                        .paymentType(input.getPaymentType())
                        .total(input.getTotal())
                        .userId(input.getUserId())
                        .petrolPumpId(input.getPetrolPumpId())
                        .soldDate(input.getSoldDate())
                        .status(EfuelConstants.APPROVED)
                        .build();

                nonFuelSaleList.add(sale);
            }

            nonFuelSaleRepository.saveAll(nonFuelSaleList);
            return "Non-Fuel Sale Excel data uploaded successfully (" + nonFuelSaleList.size() + " rows).";

        } catch (Exception e) {
            log.error("Error saving Non-Fuel Sale Excel data: {}", e.getMessage(), e);
            throw new RuntimeException("Failed to save Excel data: " + e.getMessage());
        }
    }


    private Double parseDoubleSafe(String value) {
        try {
            return (value == null || value.isEmpty()) ? 0.0 : Double.parseDouble(value);
        } catch (Exception e) {
            return 0.0;
        }
    }

    private Integer parseIntSafe(String value) {
        try {
            return (value == null || value.isEmpty()) ? null : Integer.parseInt(value);
        } catch (Exception e) {
            return null;
        }
    }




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
                nonFuelStockRepository.save(stock);

                // Create sale entry
                NonFuelSale nonFuelSale = NonFuelSale.builder()
                        .productName(nonFuelSaleInput.getProductName())
                        .productCategory(nonFuelSaleInput.getProductCategory())
                        .productType(nonFuelSaleInput.getProductType())
                        .uomQty(nonFuelSaleInput.getUomQty())
                        .total(nonFuelSaleInput.getTotal())
                        .paymentType(nonFuelSaleInput.getPaymentType())
                        .petrolPumpId(nonFuelSaleInput.getPetrolPumpId())
                        .status(EfuelConstants.APPROVED)
                        .userId(nonFuelSaleInput.getUserId())
                        .soldDate(nonFuelSaleInput.getSoldDate())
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
            request.setData(Map.of("action","NonFuelSaleNotification"));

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

    @Override
    public Map<String, Object> getCategoryWiseNonFuelSaleForSale(Integer petrolPumpId, String soldDate) {
        try {
            if (soldDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelSale> sales = nonFuelSaleRepository.getByPetrolPumpIdAndSoldDate(petrolPumpId, soldDate);
            System.err.println("NonFuel size:"+ sales.size());
            System.err.println("NonFuel sale:"+ sales.get(0));
//            List<ProductDetails> productDetails = productRepository.getByPetrolPumpIdAndSoldDate(petrolPumpId, soldDate);
//            System.err.println("product details size:"+ productDetails.size());
//            System.err.println("product details: "+ productDetails.get(0));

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
//            for (ProductDetails pd : productDetails) {
//                String category = pd.getProductCategory();
//                String productType = pd.getProductType();
//                String productName = pd.getProductName();
//                String key = category + "|" + productType + "|" + productName;
//
//                if (!addedProductKeys.contains(key)) {
//                    // Find or create category group
//                    CategoryWiseNonFuelSaleResponse categoryGroup = responseList.stream()
//                            .filter(c -> c.getCategory().equals(category))
//                            .findFirst()
//                            .orElseGet(() -> {
//                                CategoryWiseNonFuelSaleResponse newCat = new CategoryWiseNonFuelSaleResponse(category, new ArrayList<>());
//                                responseList.add(newCat);
//                                return newCat;
//                            });
//
//                    // Find or create product type group
//                    ProductTypeGroup typeGroup = categoryGroup.getProductType().stream()
//                            .filter(t -> t.getProductType().equals(productType))
//                            .findFirst()
//                            .orElseGet(() -> {
//                                ProductTypeGroup newType = new ProductTypeGroup(productType, new ArrayList<>());
//                                categoryGroup.getProductType().add(newType);
//                                return newType;
//                            });
//
//                    // Add the product with paymentType = null
//                    typeGroup.getProduct().add(new NonFuelSaleProductDetailResponse(
//                            productName,
//                            pd.getUomQuantity(),
//                            null,
//                            pd.getPrice()
//                    ));
//
//                    addedProductKeys.add(key); // track it
//                }
//            }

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
    public Map<String, Object> getLastMonthsWiseNonFuelSalesSummary(Integer petrolPumpId) {
        if (petrolPumpId == null) {
            throw new IllegalArgumentException("Petrol Pump ID is required.");
        }

        LocalDateTime startOfYear = LocalDate.now().withDayOfYear(1).atStartOfDay();
        LocalDateTime endOfYear = startOfYear.plusYears(1).minusSeconds(1);

        List<Object[]> nonFuelSales = nonFuelSaleRepository.fetchNonFuelSalesSummary(petrolPumpId, startOfYear);
        List<Object[]> productSales = productRepository.fetchProductDetailsSalesSummary(petrolPumpId, startOfYear);

        Map<Integer, Map<String, Double>> monthlyProductMap = new HashMap<>();
        mergeData(nonFuelSales, monthlyProductMap);
        mergeData(productSales, monthlyProductMap);

        List<Map<String, Object>> responseData = IntStream.rangeClosed(1, 12)
                .mapToObj(month -> {
                    Map<String, Object> monthData = new HashMap<>();
                    monthData.put("month", Month.of(month).getDisplayName(TextStyle.FULL, Locale.ENGLISH));

                    Map<String, Double> productMap = monthlyProductMap.getOrDefault(month, Collections.emptyMap());
                    List<Map<String, Object>> products = productMap.entrySet().stream()
                            .map(entry -> {
                                Map<String, Object> product = new HashMap<>();
                                product.put("productType", entry.getKey());
                                product.put("totalAmount", entry.getValue());
                                return product;
                            })
                            .collect(Collectors.toList());

                    monthData.put("product", products);
                    return monthData;
                })
                .toList();

        return Map.of(
                "status", "success",
                "message", "Yearly non-fuel sales summary",
                "data", responseData
        );
    }

    private void mergeData(List<Object[]> dataList, Map<Integer, Map<String, Double>> targetMap) {
        for (Object[] row : dataList) {
            if (row.length < 3 || row[0] == null || row[2] == null) continue;

            String productType = String.valueOf(row[0]);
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

