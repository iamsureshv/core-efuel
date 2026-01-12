package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.FuelPurchaseInput;
import com.efuel.input.FuelTypeInput;
import com.efuel.input.NonFuelPurchaseInput;
import com.efuel.input.ProductInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.MonthlyPurchaseResponse;
import com.efuel.response.MultipleImageResponse;
import com.efuel.response.PurchaseListResponse;
import com.efuel.service.PurchaseService;
import jakarta.persistence.criteria.CriteriaBuilder;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.TextStyle;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
public class PurchaseServiceImpl implements PurchaseService {
    private final PurchaseRepository purchaseRepository;
    private final PurchaseFuelTypeRepository purchaseFuelTypeRepository;
    private final PetrolPumpRepository petrolPumpRepository;
    private final PurchaseProductRepository purchaseProductRepository;
    private final UploadImageHelper uploadImageHelper;
    private final ProductsDetailsRepository productsDetailsRepository;
    private final NonFuelStockRepository nonFuelStockRepository;
    private final PetrolPumpDropDownRepository petrolPumpDropDownRepository;
    private final NonFuelProductsRepository nonFuelProductsRepository;



    @Value("${shift.upload.path}")
    private String uploadPath;

    @Override
    public String saveFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf) {
        try {
            if (purchaseRepository.existsByInvoiceNo(fuelData.getInvoiceNo())) {
                throw new RuntimeException("Invoice number already exists. Please use a unique invoice number.");
            }

            if (invoicePdf != null && !invoicePdf.isEmpty()) {
                MultipleImageResponse response = uploadImageHelper.uploadImages(List.of(invoicePdf));
                if (EfuelConstants.SUCCESS.equals(response.getStatus()) && !response.getFileNames().isEmpty()) {
                    String filePath = response.getFileNames().get(0);
                    fuelData.setInvoicePdf(filePath);
                }
            }

            Optional<PetrolPump> optionalPump = petrolPumpRepository.findById(fuelData.getPetrolPumpId());
            if (optionalPump.isEmpty()) {
                throw new RuntimeException("Petrol Pump not found with ID: " + fuelData.getPetrolPumpId());
            }

            PetrolPump pump = optionalPump.get();
            PurchaseDetails purchase = new PurchaseDetails();
            purchase.setInvoicePdf(fuelData.getInvoicePdf());
            purchase.setVendorName(fuelData.getVendorName());
            purchase.setInvoiceDate(fuelData.getInvoiceDate());
            purchase.setDeliveryDate(fuelData.getDeliveryDate());
            purchase.setInvoiceNo(fuelData.getInvoiceNo());
            purchase.setInvoiceAmount(fuelData.getInvoiceAmount());
            purchase.setRoundOff(fuelData.getRoundOff());
            purchase.setPurchaseRequestType(EfuelConstants.FUEL);
            purchase.setPetrolPump(pump);

            PurchaseDetails savedPurchase = purchaseRepository.save(purchase);

            if (fuelData.getFuelTypes() != null && !fuelData.getFuelTypes().isEmpty()) {
                validateUniqueFuelTypes(fuelData.getFuelTypes());

                List<PurchaseFuelType> purchaseFuelTypes = new ArrayList<>();

                for (FuelTypeInput typeInput : fuelData.getFuelTypes()) {
                    PurchaseFuelType typeEntity = new PurchaseFuelType();
                    typeEntity.setPurchaseDetails(savedPurchase);
                    typeEntity.setFuelType(typeInput.getFuelType());
                    typeEntity.setLitres(typeInput.getLitres());
                    typeEntity.setBaseValue(typeInput.getBaseValue());
                    typeEntity.setVat(typeInput.getVat());
                    typeEntity.setTcs(typeInput.getTcs());
                    typeEntity.setAmount(typeInput.getAmount());
                    purchaseFuelTypes.add(typeEntity);
                }
                purchaseFuelTypeRepository.saveAll(purchaseFuelTypes);
            }
            return EfuelConstants.FUEL_PURCHASE_SUCCESSFULL;

        } catch (DataIntegrityViolationException ex) {
            if (ex.getMessage().contains("purchase_details_invoice_no_key")) {
                throw new RuntimeException("Invoice number already exists. Please use a unique invoice number.");
            }
            throw new RuntimeException("Data integrity error: " + ex.getMessage());
        } catch (Exception e) {
            log.error("Error while saving fuel purchase", e);
            throw new RuntimeException("Failed to save fuel purchase: " + e.getMessage());
        }
    }

    private String getContentType(String fileName) {
        String lower = fileName.toLowerCase();
        if (lower.endsWith(".pdf")) return "application/pdf";
        if (lower.endsWith(".png")) return "image/png";
        if (lower.endsWith(".jpeg") || lower.endsWith(".jpg")) return "image/jpeg";
        return "application/octet-stream";
    }

    @Override
    public String saveNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf) {
        try {
            if (purchaseRepository.existsByInvoiceNo(fuelData.getInvoiceNo())) {
                throw new RuntimeException("Invoice number already exists. Please use a unique invoice number.");
            }

            if (invoicePdf != null && !invoicePdf.isEmpty()) {
                MultipleImageResponse response = uploadImageHelper.uploadImages(List.of(invoicePdf));
                if (EfuelConstants.SUCCESS.equals(response.getStatus()) && !response.getFileNames().isEmpty()) {
                    fuelData.setInvoicePdf(response.getFileNames().get(0));
                }
            }

            Optional<PetrolPump> optionalPump = petrolPumpRepository.findById(fuelData.getPetrolPumpId());
            if (optionalPump.isEmpty()) {
                throw new RuntimeException("Petrol Pump not found with ID: " + fuelData.getPetrolPumpId());
            }

            validateUniqueProducts(fuelData.getProductInputs());

            PetrolPump pump = optionalPump.get();

            PurchaseDetails purchase = new PurchaseDetails();
            purchase.setInvoicePdf(fuelData.getInvoicePdf());
            purchase.setVendorName(fuelData.getVendorName());
            purchase.setInvoiceDate(fuelData.getInvoiceDate());
            purchase.setDeliveryDate(fuelData.getDeliveryDate());
            purchase.setInvoiceNo(fuelData.getInvoiceNo());
            purchase.setRoundOff(fuelData.getRoundOff());
            purchase.setCgst(fuelData.getCgst());
            purchase.setSgst(fuelData.getSgst());
            purchase.setGrossAmount(fuelData.getGrossAmount());
            purchase.setSchemaDiscount(fuelData.getSchemaDiscount());
            purchase.setTaxableAmount(fuelData.getTaxableAmount());
            purchase.setNetTotal(fuelData.getNetTotal());
            purchase.setInvoiceAmount(fuelData.getInvoiceAmount());
            purchase.setPetrolPump(pump);
            purchase.setPurchaseRequestType(EfuelConstants.NON_FUEL);

            PurchaseDetails savedPurchase = purchaseRepository.save(purchase);

            if (fuelData.getProductInputs() != null && !fuelData.getProductInputs().isEmpty()) {

                List<String> productNames = fuelData.getProductInputs().stream()
                        .map(ProductInput::getProductName)
                        .distinct()
                        .collect(Collectors.toList());

                List<String> productCategories = fuelData.getProductInputs().stream()
                        .map(ProductInput::getProductCategory)
                        .distinct()
                        .collect(Collectors.toList());

                List<String> productTypes = fuelData.getProductInputs().stream()
                        .map(ProductInput::getProductType)
                        .distinct()
                        .collect(Collectors.toList());
                List<NonFuelStock> existingStocks = nonFuelStockRepository
                        .findByPetrolPumpIdAndProductNameInAndProductCategoryInAndProductTypeIn(
                                pump.getId(), productNames, productCategories, productTypes);

                Map<String, NonFuelStock> stockMap = existingStocks.stream()
                        .collect(Collectors.toMap(
                                s -> s.getProductName() + "|" + s.getProductCategory() + "|" + s.getProductType(),
                                s -> s
                        ));

                List<PurchaseProduct> purchaseProducts = new ArrayList<>();
                List<NonFuelStock> stocksToSave = new ArrayList<>();

                for (ProductInput input : fuelData.getProductInputs()) {
                    appendToDropdownIfMissing("product_category", input.getProductCategory(), pump.getId(), input);
                    appendToDropdownIfMissing("product_type", input.getProductType(), pump.getId(), input);
                    appendToDropdownIfMissing("product_name", input.getProductName(), pump.getId(), input);

                    PurchaseProduct product = new PurchaseProduct();
                    product.setPurchaseDetails(savedPurchase);
                    product.setProductName(input.getProductName());
                    product.setProductCategory(input.getProductCategory());
                    product.setProductType(input.getProductType());
                    product.setPrice(input.getPrice());
                    product.setUomQuantity(input.getUomQuantity());
                    purchaseProducts.add(product);

                    String key = input.getProductName() + "|" + input.getProductCategory() + "|" + input.getProductType();
                    NonFuelStock stock = stockMap.get(key);

                    if (stock != null) {
                        stock.setQuantity((stock.getQuantity() != null ? stock.getQuantity() : 0) + input.getUomQuantity());
                    } else {
                        stock = NonFuelStock.builder()
                                .petrolPumpId(pump.getId())
                                .productName(input.getProductName())
                                .productCategory(input.getProductCategory())
                                .productType(input.getProductType())
                                .quantity(input.getUomQuantity())
                                .price(input.getPrice())
                                .status(EfuelConstants.STATUS_ACTIVE)
                                .build();
                        stockMap.put(key, stock);
                    }

                    Optional<ProductsDetails> existingProductOpt = Optional.ofNullable(productsDetailsRepository
                            .findByPetrolPumpIdAndProductCategoryAndProductTypeAndProductName(
                                    pump.getId(),
                                    input.getProductCategory(),
                                    input.getProductType(),
                                    input.getProductName()
                            ));

                    if (existingProductOpt.isPresent()) {
                        ProductsDetails existingProduct = existingProductOpt.get();

                        double oldQuantity = Double.parseDouble(existingProduct.getQuantity());
                        double oldPrice = existingProduct.getPrice();
                        double newQuantity = input.getUomQuantity();
                        double newPrice = input.getPrice();

                        double updatedQuantity = oldQuantity + newQuantity;
                        double weightedAvgPrice = ((oldQuantity * oldPrice) + (newQuantity * newPrice)) / updatedQuantity;

                        existingProduct.setQuantity(String.valueOf(updatedQuantity));
                        existingProduct.setPricePerUnit(weightedAvgPrice);
                        existingProduct.setPrice(input.getPrice());

                        productsDetailsRepository.save(existingProduct);
                    } else {
                        ProductsDetails newProduct = new ProductsDetails();
                        newProduct.setPetrolPumpId(pump.getId());
                        newProduct.setProductCategory(input.getProductCategory());
                        newProduct.setProductType(input.getProductType());
                        newProduct.setProductName(input.getProductName());
                        newProduct.setQuantity(String.valueOf(input.getUomQuantity()));
                        newProduct.setPrice(input.getPrice());

                        productsDetailsRepository.save(newProduct);
                    }

                    stocksToSave.add(stock);
                }

                purchaseProductRepository.saveAll(purchaseProducts);
                nonFuelStockRepository.saveAll(stocksToSave);
            }

            return EfuelConstants.NON_FUEL_PURCHASE_SUCCESSFULL;

        } catch (DataIntegrityViolationException ex) {
            if (ex.getMessage().contains("purchase_details_invoice_no_key")) {
                throw new RuntimeException("Invoice number already exists. Please use a unique invoice number.");
            }
            throw new RuntimeException("Data integrity error: " + ex.getMessage());
        } catch (Exception e) {
            log.error("Error while saving non-fuel purchase", e);
            throw new RuntimeException("Failed to save non-fuel purchase: " + e.getMessage());
        }
    }


    private final Map<String, ProductsDetails> tempProductDetailsMap = new HashMap<>();

    private void appendToDropdownIfMissing(String key, String value, Integer petrolPumpId, ProductInput input) {
        if (value == null || value.trim().isEmpty()) return;

        value = value.trim();
        boolean existsInCommon = false;

        switch (key) {
            case "product_category" -> existsInCommon = nonFuelProductsRepository.existsSanitizedProductCategory(value);
            case "product_type"     -> existsInCommon = nonFuelProductsRepository.existsSanitizedProductType(value);
            case "product_name"     -> existsInCommon = nonFuelProductsRepository.existsSanitizedProductName(value);
            default -> throw new IllegalArgumentException("Invalid key: " + key);
        }

        if (existsInCommon) {
            System.out.println("Skipping appending '" + value + "' because it already exists (with or without #true).");
            return;
        }

        Optional<PetrolPumpDropDown> existing = petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, petrolPumpId);
        String flaggedValue = value + "#true";
        boolean isNewValue = false;

        if (existing.isPresent()) {
            PetrolPumpDropDown dropDown = existing.get();

            List<String> existingRawValues = Arrays.stream(dropDown.getValue().split(","))
                    .map(s -> s.split("#")[0].trim().toLowerCase())
                    .toList();

            String normalizedInput = value.toLowerCase();

            boolean alreadyExists = existingRawValues.stream()
                    .anyMatch(existingValue -> existingValue.equals(normalizedInput));

            if (!alreadyExists) {
                dropDown.setValue(dropDown.getValue() + "," + flaggedValue);
                petrolPumpDropDownRepository.save(dropDown);
                isNewValue = true;
            }

        } else {
            PetrolPumpDropDown newEntry = new PetrolPumpDropDown();
            newEntry.setKey(key);
            newEntry.setValue(flaggedValue);
            newEntry.setPetrolPumpId(petrolPumpId);
            petrolPumpDropDownRepository.save(newEntry);
            isNewValue = true;
        }

        if (isNewValue) {
            insertProductDetailsWithTrueFlag(petrolPumpId, input);
        }
    }
    private void insertProductDetailsWithTrueFlag(Integer petrolPumpId, ProductInput input) {
        String baseCategory = input.getProductCategory().trim();
        String baseType = input.getProductType().trim();
        String baseName = input.getProductName().trim();
        boolean exists = productsDetailsRepository.existsByPetrolPumpIdAndProductCategoryIgnoreCaseAndProductTypeIgnoreCaseAndProductNameIgnoreCase(
                petrolPumpId, baseCategory, baseType, baseName
        );

        if (exists) {
            System.out.println("✔️ Skipping insert: entry already exists without #true: "
                    + baseCategory + ", " + baseType + ", " + baseName);
            return;
        }

        // Now add #true because base doesn't exist
        String category = baseCategory + "#true";
        String type = baseType + "#true";
        String name = baseName + "#true";
        String compositeKey = category + "|" + type + "|" + name + "|" + petrolPumpId;

        if (!tempProductDetailsMap.containsKey(compositeKey)) {
            ProductsDetails product = new ProductsDetails();
            product.setPetrolPumpId(petrolPumpId);
            product.setProductCategory(category);
            product.setProductType(type);
            product.setProductName(name);
            product.setQuantity("0");
            product.setPrice(0.0);
            tempProductDetailsMap.put(compositeKey, product);
        }
    }


    private void saveFinalProductDetailsFromMap() {
        for (ProductsDetails product : tempProductDetailsMap.values()) {
            boolean exists = productsDetailsRepository.existsByPetrolPumpIdAndProductCategoryAndProductTypeAndProductName(
                    product.getPetrolPumpId(),
                    product.getProductCategory(),
                    product.getProductType(),
                    product.getProductName()
            );

            if (!exists) {
                productsDetailsRepository.save(product);
            }
        }
        tempProductDetailsMap.clear();
    }



    @Override
    public List<MonthlyPurchaseResponse> getMonthlyPurchases(Integer petrolPumpId) {
        List<PurchaseDetails> allPurchases = purchaseRepository.getPurchasesByPetrolPump(petrolPumpId);

        allPurchases.sort(Comparator.comparing(PurchaseDetails::getCreatedTime).reversed());

        Map<YearMonth, List<PurchaseListResponse>> groupedPurchases = new TreeMap<>(
                Comparator.reverseOrder()
        );

        for (PurchaseDetails purchase : allPurchases) {
            YearMonth ym = YearMonth.from(purchase.getCreatedTime());

            PurchaseListResponse purchaseListInput = new PurchaseListResponse(
                    purchase.getVendorName(),
                    purchase.getInvoiceDate(),
                    purchase.getInvoiceNo(),
                    purchase.getId(),
                    purchase.getPurchaseRequestType()
            );

            groupedPurchases
                    .computeIfAbsent(ym, k -> new ArrayList<>())
                    .add(purchaseListInput);
        }

        List<MonthlyPurchaseResponse> monthlyPurchases = new ArrayList<>();
        for (Map.Entry<YearMonth, List<PurchaseListResponse>> entry : groupedPurchases.entrySet()) {
//            entry.getValue().sort(Comparator.comparing(PurchaseListResponse::getInvoiceDate).reversed());

            DateTimeFormatter dtf = DateTimeFormatter.ofPattern("dd-MM-yyyy");

            entry.getValue().sort((a, b) -> {
                LocalDate d1 = LocalDate.parse(a.getInvoiceDate(), dtf);
                LocalDate d2 = LocalDate.parse(b.getInvoiceDate(), dtf);
                return d2.compareTo(d1);  // latest first
            });


            String monthName = entry.getKey().getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
            String monthYear = monthName + "-" + entry.getKey().getYear();

            monthlyPurchases.add(new MonthlyPurchaseResponse(monthYear, entry.getValue()));
        }

        return monthlyPurchases;
    }


    private void validateUniqueProducts(List<ProductInput> products) {
        Set<String> productNameSet = new HashSet<>();
        for (ProductInput product : products) {
            String name = product.getProductName().trim().toUpperCase();
            if (!productNameSet.add(name)) {
                throw new IllegalArgumentException("Duplicate product detected: " + product.getProductName());
            }
        }
    }


    private void validateUniqueFuelTypes(List<FuelTypeInput> fuelTypes) {
        Set<String> fuelTypeSet = new HashSet<>();
        for (FuelTypeInput type : fuelTypes) {
            String typeName = type.getFuelType().trim().toUpperCase();
            if (!fuelTypeSet.add(typeName)) {
                throw new IllegalArgumentException("Duplicate fuel type detected: " + type.getFuelType());
            }
        }
    }

    @Override
    @Transactional
    public List<Map<String, Object>> getFuelPurchaseDetailsByPurchaseIdAndType(
            Integer purchaseId, String purchaseReqType) throws Exception {
        log.info("Fetching PurchaseDetails for ID: {}, Type: {}", purchaseId, purchaseReqType);
        List<PurchaseDetails> purchaseDetailsList =
                purchaseRepository.findByIdAndPurchaseRequestTypeWithDetails(purchaseId, purchaseReqType);

        if (purchaseDetailsList.isEmpty()) {
            log.warn("No matching records found.");
            return Collections.emptyList();
        }

        Map<String, Object> responseMap = new LinkedHashMap<>();
        PurchaseDetails sample = purchaseDetailsList.get(0);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        responseMap.put(EfuelConstants.PETROL_PUMP_ID, sample.getPetrolPump().getId());
        responseMap.put(EfuelConstants.INVOICE_PDF_FILE_NAME, sample.getInvoicePdf());
        if (sample.getInvoicePdf() != null) {
            responseMap.put(EfuelConstants.INVOICE_PDF, null);
        }

        if (purchaseReqType.equalsIgnoreCase(EfuelConstants.FUEL)) {
            Map<String, Object> fuelData = new LinkedHashMap<>();
            fuelData.put(EfuelConstants.VENDOR_NAME, sample.getVendorName());
            fuelData.put(EfuelConstants.INVOICE_DATE, sample.getInvoiceDate());
            fuelData.put(EfuelConstants.INVOICE_AMOUNT,sample.getInvoiceAmount());
            fuelData.put(EfuelConstants.DELIVERY_DATE, sample.getDeliveryDate());
            fuelData.put(EfuelConstants.INVOICE_NO, sample.getInvoiceNo());
            fuelData.put(EfuelConstants.ROUNDOFF, sample.getRoundOff());
            fuelData.put(EfuelConstants.PURCHASE_ID, sample.getId());

            responseMap.put(EfuelConstants.FUEL_DATA, fuelData);

            List<Map<String, Object>> fuelTypes = sample.getFuelDetails().stream().map(f -> {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put(EfuelConstants.ID, f.getId());
                m.put(EfuelConstants.FUEL_TYPE, f.getFuelType());
                m.put(EfuelConstants.LITRES, f.getLitres());
                m.put(EfuelConstants.BASE_VALUE, f.getBaseValue());
                m.put(EfuelConstants.VAT, f.getVat());
                m.put(EfuelConstants.TCS, f.getTcs());
                m.put(EfuelConstants.AMOUNT, f.getAmount());
                return m;
            }).collect(Collectors.toList());

            responseMap.put(EfuelConstants.FUEL_TYPES, fuelTypes);

        } else if (purchaseReqType.equalsIgnoreCase(EfuelConstants.NON_FUEL)) {
            Map<String, Object> nonFuelData = new LinkedHashMap<>();
            nonFuelData.put(EfuelConstants.VENDOR_NAME, sample.getVendorName());
            nonFuelData.put(EfuelConstants.INVOICE_DATE, sample.getInvoiceDate());
            nonFuelData.put(EfuelConstants.DELIVERY_DATE, sample.getDeliveryDate());
            nonFuelData.put(EfuelConstants.INVOICE_NO, sample.getInvoiceNo());
            nonFuelData.put(EfuelConstants.ROUNDOFF, sample.getRoundOff());
            nonFuelData.put(EfuelConstants.PETROL_PUMP_ID, sample.getPetrolPump().getId());
            nonFuelData.put(EfuelConstants.GROSS_AMOUNT, sample.getGrossAmount());
            nonFuelData.put(EfuelConstants.SCHEMA_DISCOUNT, sample.getSchemaDiscount());
            nonFuelData.put(EfuelConstants.TAXABLE_AMOUNT, sample.getTaxableAmount());
            nonFuelData.put(EfuelConstants.CGST, sample.getCgst());
            nonFuelData.put(EfuelConstants.SGST, sample.getSgst());
            nonFuelData.put(EfuelConstants.NETTOTAL, sample.getNetTotal());
            nonFuelData.put(EfuelConstants.INVOICE_AMOUNT, sample.getInvoiceAmount());
            nonFuelData.put(EfuelConstants.PURCHASE_ID, sample.getId());

            responseMap.put(EfuelConstants.NON_FUEL_DATA, nonFuelData);

            List<Map<String, Object>> products = sample.getProductDetails().stream().map(p -> {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put(EfuelConstants.ID, p.getId());
                m.put(EfuelConstants.PRODUCTCATEGORY, p.getProductCategory());
                m.put(EfuelConstants.PRODUCTTYPE, p.getProductType());
                m.put(EfuelConstants.PRODUCTNAME, p.getProductName());
                m.put(EfuelConstants.PRICE, p.getPrice());
                m.put(EfuelConstants.UOMQUANTITY, p.getUomQuantity());
                return m;
            }).collect(Collectors.toList());

            responseMap.put(EfuelConstants.PRODUCT_DETAILS, products);
        }

        return List.of(responseMap);
    }


    public String updateFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf) throws Exception {
        Optional<PurchaseDetails> optionalPurchase = purchaseRepository.findById(fuelData.getPurchaseId());
        if (optionalPurchase.isEmpty()) {
            throw new RuntimeException("Fuel Purchase not found for ID: " + fuelData.getPurchaseId());
        }

        PurchaseDetails purchase = optionalPurchase.get();
        purchase.setInvoiceNo(fuelData.getInvoiceNo());
        purchase.setInvoiceAmount(fuelData.getInvoiceAmount());
        purchase.setVendorName(fuelData.getVendorName());
        purchase.setInvoiceDate(fuelData.getInvoiceDate());
        purchase.setDeliveryDate(fuelData.getDeliveryDate());
        purchase.setRoundOff(fuelData.getRoundOff());

        if (invoicePdf != null && !invoicePdf.isEmpty()) {
            List<MultipartFile> imageFiles = Collections.singletonList(invoicePdf);
            MultipleImageResponse receiptUploadResponse = uploadImageHelper.uploadImages(imageFiles);
            if (EfuelConstants.SUCCESS.equals(receiptUploadResponse.getStatus())) {
                purchase.setInvoicePdf(receiptUploadResponse.getFileNames().get(0));
            } else {
                throw new RuntimeException("Failed to upload updated receipt image");
            }
        }

        Set<PurchaseFuelType> updatedFuelTypes = new HashSet<>();

        for (FuelTypeInput fuelInput : fuelData.getFuelTypes()) {
            PurchaseFuelType fuelType;

            if (fuelInput.getId() != null) {
                fuelType = purchaseFuelTypeRepository.findById(fuelInput.getId())
                        .orElseThrow(() -> new RuntimeException("FuelType not found: " + fuelInput.getId()));
            } else {
                fuelType = new PurchaseFuelType();
                fuelType.setPurchaseDetails(purchase);
            }

            fuelType.setFuelType(fuelInput.getFuelType());
            fuelType.setLitres(fuelInput.getLitres());
            fuelType.setBaseValue(fuelInput.getBaseValue());
            fuelType.setVat(fuelInput.getVat());
            fuelType.setTcs(fuelInput.getTcs());
            fuelType.setAmount(fuelInput.getAmount());

            updatedFuelTypes.add(fuelType);
        }

        purchase.setFuelDetails(updatedFuelTypes);
        purchaseRepository.save(purchase);

        return "Fuel purchase updated successfully.";
    }

    @Override
    @Transactional
    public String updateNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf) throws Exception {

        Optional<PurchaseDetails> optionalPurchase = purchaseRepository.findById(fuelData.getPurchaseId());
        if (optionalPurchase.isEmpty()) {
            throw new RuntimeException("Fuel Purchase not found for ID: " + fuelData.getPurchaseId());
        }

        PurchaseDetails purchase = optionalPurchase.get();
        purchase.setInvoiceNo(fuelData.getInvoiceNo());
        purchase.setVendorName(fuelData.getVendorName());
        purchase.setInvoiceDate(fuelData.getInvoiceDate());
        purchase.setDeliveryDate(fuelData.getDeliveryDate());
        purchase.setRoundOff(fuelData.getRoundOff());
        purchase.setSgst(fuelData.getSgst());
        purchase.setCgst(fuelData.getCgst());
        purchase.setInvoiceAmount(fuelData.getInvoiceAmount());
        purchase.setTaxableAmount(fuelData.getTaxableAmount());
        purchase.setSchemaDiscount(fuelData.getSchemaDiscount());
        purchase.setNetTotal(fuelData.getNetTotal());
        purchase.setGrossAmount(fuelData.getGrossAmount());
        if (invoicePdf != null && !invoicePdf.isEmpty()) {
            List<MultipartFile> imageFiles = Collections.singletonList(invoicePdf);
            MultipleImageResponse receiptUploadResponse = uploadImageHelper.uploadImages(imageFiles);
            if (EfuelConstants.SUCCESS.equals(receiptUploadResponse.getStatus())) {
                purchase.setInvoicePdf(receiptUploadResponse.getFileNames().get(0));
            } else {
                throw new RuntimeException("Failed to upload updated receipt image");
            }
        }
        Set<PurchaseProduct> updatedPurchaseProduct = new HashSet<>();

        for (ProductInput input : fuelData.getProductInputs()) {
            PurchaseProduct product = new PurchaseProduct();
            product.setId(input.getId());

            product.setProductName(input.getProductName());
            product.setUomQuantity(input.getUomQuantity());
            product.setProductType(input.getProductType());
            product.setProductCategory(input.getProductCategory());
            product.setPrice(input.getPrice());
            product.setPurchaseDetails(purchase);
            updatedPurchaseProduct.add(product);
        }
        purchase.setProductDetails(updatedPurchaseProduct);
        purchaseRepository.save(purchase);

        return "Non-fuel purchase updated successfully!";
    }

    @Override
    public List<PurchaseDetails> getPurchasesBetweenDatesAndPump(LocalDate startDate, LocalDate endDate, Integer petrolPumpId) {
        LocalDateTime startDateTime = startDate.atStartOfDay();
        LocalDateTime endDateTime = endDate.atTime(23, 59, 59);

        if (petrolPumpId != null) {
            return purchaseRepository.getRecordsByCreatedDateAndPetrolPumpId(startDateTime, endDateTime, petrolPumpId);
        } else {
            return purchaseRepository.getRecordsByCreatedDate(startDateTime, endDateTime);
        }
    }

    public byte[] generateExcel(List<PurchaseDetails> purchases) throws IOException {
        try {
            if (CollectionUtils.isEmpty(purchases)){
                throw new IllegalArgumentException(EfuelConstants.NO_PURCHASE_DATA_AVAILABLE_TO_GENERATE_THE_REPORT);
            }
            Workbook workbook = new XSSFWorkbook();

            Sheet fuelSheet = workbook.createSheet("Fuel Purchases");
            Sheet nonFuelSheet = workbook.createSheet("Non-Fuel Purchases");

            CreationHelper creationHelper = workbook.getCreationHelper();
            CellStyle dateCellStyle = workbook.createCellStyle();
            dateCellStyle.setDataFormat(creationHelper.createDataFormat().getFormat("dd-MM-yyyy"));

            String[] nonFuelHeaders = {
                    EfuelConstants.DATE, EfuelConstants.INVOICE_NO, EfuelConstants.GROSS_AMOUNT,
                    EfuelConstants.SCHEMA_DISCOUNT, EfuelConstants.TAXABLE_AMOUNT, EfuelConstants.CGST,
                    EfuelConstants.SGST, EfuelConstants.NETTOTAL, EfuelConstants.ROUNDOFF, EfuelConstants.INVOICE_AMOUNT
            };

            String[] fuelHeaders = {
                    EfuelConstants.SL_NO, EfuelConstants.INVOICE_DATE, EfuelConstants.INVOICE_NO, EfuelConstants.DELIVERY_DATE,
                    EfuelConstants.MS_LITRES, EfuelConstants.MS_BASE_VALUE, EfuelConstants.MS_VAT, EfuelConstants.MS_TCS, EfuelConstants.MS_AMOUNT,
                    EfuelConstants.XP95_LITRES, EfuelConstants.XP95_BASE_VALUE, EfuelConstants.XP95_VAT, EfuelConstants.XP95_TCS, EfuelConstants.XP95_AMOUNT,
                    EfuelConstants.HSD_LITRES, EfuelConstants.HSD_BASE_VALUE, EfuelConstants.HSD_VAT, EfuelConstants.HSD_TCS,
                    EfuelConstants.XG_LITRES, EfuelConstants.XG_BASE_VALUE, EfuelConstants.XG_VAT, EfuelConstants.XG_TCS, EfuelConstants.XG_AMOUNT,
                    EfuelConstants.ROUNDOFF, EfuelConstants.TOTAL_AMOUNT
            };

            createHeaderRow(nonFuelSheet, nonFuelHeaders);
            createHeaderRow(fuelSheet, fuelHeaders);

            int fuelRowNum = 1;
            int nonFuelRowNum = 1;
            int slNo = 1;

            for (PurchaseDetails purchase : purchases) {
                boolean isFuel = purchase.getFuelDetails() != null && !purchase.getFuelDetails().isEmpty();

                if (!isFuel) {
                    Row row = nonFuelSheet.createRow(nonFuelRowNum++);
                    setDateCellValue(row, 0, String.valueOf(purchase.getCreatedTime()), dateCellStyle);
                    setCellValue(row, 1, purchase.getInvoiceNo());
                    setCellValue(row, 2, purchase.getGrossAmount());
                    setCellValue(row, 3, purchase.getSchemaDiscount());
                    setCellValue(row, 4, purchase.getTaxableAmount());
                    setCellValue(row, 5, purchase.getCgst());
                    setCellValue(row, 6, purchase.getSgst());
                    setCellValue(row, 7, purchase.getNetTotal());
                    setCellValue(row, 8, purchase.getRoundOff());
                    setCellValue(row, 9, purchase.getInvoiceAmount());
                } else {
                    Row row = fuelSheet.createRow(fuelRowNum++);

                    setCellValue(row, 0, String.valueOf(slNo++));
                    setDateCellValue(row, 1, purchase.getInvoiceDate(), dateCellStyle);
                    setCellValue(row, 2, purchase.getInvoiceNo());
                    setDateCellValue(row, 3, purchase.getDeliveryDate(), dateCellStyle);

                    PurchaseFuelType ms = getFuelByType(purchase, EfuelConstants.MS);
                    setCellValue(row, 4, ms != null ? ms.getLitres() : null);
                    setCellValue(row, 5, ms != null ? ms.getBaseValue() : null);
                    setCellValue(row, 6, ms != null ? ms.getVat() : null);
                    setCellValue(row, 7, ms != null ? ms.getTcs() : null);
                    setCellValue(row, 8, ms != null ? ms.getAmount() : null);

                    PurchaseFuelType xp95 = getFuelByType(purchase, EfuelConstants.XP95);
                    setCellValue(row, 9, xp95 != null ? xp95.getLitres() : null);
                    setCellValue(row, 10, xp95 != null ? xp95.getBaseValue() : null);
                    setCellValue(row, 11, xp95 != null ? xp95.getVat() : null);
                    setCellValue(row, 12, xp95 != null ? xp95.getTcs() : null);
                    setCellValue(row, 13, xp95 != null ? xp95.getAmount() : null);

                    PurchaseFuelType hsd = getFuelByType(purchase, EfuelConstants.HSD);
                    setCellValue(row, 14, hsd != null ? hsd.getLitres() : null);
                    setCellValue(row, 15, hsd != null ? hsd.getBaseValue() : null);
                    setCellValue(row, 16, hsd != null ? hsd.getVat() : null);
                    setCellValue(row, 17, hsd != null ? hsd.getTcs() : null);

                    PurchaseFuelType xg = getFuelByType(purchase, EfuelConstants.XG);
                    setCellValue(row, 18, xg != null ? xg.getLitres() : null);
                    setCellValue(row, 19, xg != null ? xg.getBaseValue() : null);
                    setCellValue(row, 20, xg != null ? xg.getVat() : null);
                    setCellValue(row, 21, xg != null ? xg.getTcs() : null);
                    setCellValue(row, 22, xg != null ? xg.getAmount() : null);

                    setCellValue(row, 23, purchase.getRoundOff());
                    setCellValue(row, 24, purchase.getTotalAmount());
                }
            }

            for (int i = 0; i < fuelHeaders.length; i++) fuelSheet.autoSizeColumn(i);
            for (int i = 0; i < nonFuelHeaders.length; i++) nonFuelSheet.autoSizeColumn(i);

            try (ByteArrayOutputStream bos = new ByteArrayOutputStream()) {
                workbook.write(bos);
                return bos.toByteArray();
            } finally {
                workbook.close();
            }
        } catch (RuntimeException e) {
            throw e;
        }
    }

// Helper methods

    private void createHeaderRow(Sheet sheet, String[] headers) {
        Row headerRow = sheet.createRow(0);
        for (int i = 0; i < headers.length; i++) {
            headerRow.createCell(i).setCellValue(headers[i]);
        }
    }

    private void setCellValue(Row row, int col, String val) {
        row.createCell(col).setCellValue(val != null ? val : "");
    }

    private void setCellValue(Row row, int col, Double val) {
        row.createCell(col).setCellValue(val != null ? val : 0.0);
    }

    private void setDateCellValue(Row row, int col, String dateStr, CellStyle style) {
        if (dateStr == null || dateStr.trim().isEmpty()) return;

        Cell cell = row.createCell(col);

        try {
            LocalDate parsedDate = LocalDate.parse(dateStr, DateTimeFormatter.ofPattern("dd-MM-yyyy"));
            cell.setCellValue(parsedDate.toString());
            cell.setCellStyle(style);
        } catch (DateTimeParseException e) {
            cell.setCellValue(dateStr);         }
    }



    private PurchaseFuelType getFuelByType(PurchaseDetails purchase, String type) {
        if (purchase.getFuelDetails() == null) return null;
        return purchase.getFuelDetails().stream()
                .filter(fuel -> type.equalsIgnoreCase(fuel.getFuelType()))
                .findFirst()
                .orElse(null);
    }


//    @Override
//    public String excelUploadPurchase(MultipartFile file, Integer petrolPumpId) throws IOException {
//        Workbook workbook = WorkbookFactory.create(file.getInputStream());
//        Map<String, PurchaseDetails> purchaseMap = new HashMap<>(); // Key: invoiceNo
//
//        // ===== Utility Method for Safe Cell Reading =====
//        Function<Cell, String> getCellAsString = cell -> {
//            if (cell == null) return "";
//            return switch (cell.getCellType()) {
//                case STRING -> cell.getStringCellValue().trim();
//                case NUMERIC -> {
//                    if (DateUtil.isCellDateFormatted(cell)) {
//                        yield new SimpleDateFormat("yyyy-MM-dd").format(cell.getDateCellValue());
//                    } else {
//                        yield String.valueOf((long) cell.getNumericCellValue()); // or use BigDecimal if needed
//                    }
//                }
//                case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
//                case FORMULA -> cell.getCellFormula();
//                case BLANK -> "";
//                default -> cell.toString().trim();
//            };
//        };
//
//        // ===== 1️⃣ Fuel Sheet (index 0) =====
//        Sheet fuelSheet = workbook.getSheetAt(0);
//        for (int i = 1; i <= fuelSheet.getLastRowNum(); i++) {
//            Row row = fuelSheet.getRow(i);
//            if (row == null) continue;
//
//            String invoiceNo = getCellAsString.apply(row.getCell(2));
//            if (invoiceNo.isEmpty()) continue;
//
////            Integer pumpId = (int) row.getCell(6).getNumericCellValue();
//            PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId)
//                    .orElseThrow(() -> new RuntimeException("Invalid Petrol Pump ID: " + petrolPumpId));
//
//            PurchaseDetails purchase = purchaseMap.get(invoiceNo);
//            if (purchase == null) {
//                purchase = new PurchaseDetails();
//                purchase.setVendorName(getCellAsString.apply(row.getCell(0)));
//                purchase.setInvoiceDate(getCellAsString.apply(row.getCell(1)));
//                purchase.setInvoiceNo(invoiceNo);
//                purchase.setDeliveryDate(getCellAsString.apply(row.getCell(3)));
//                purchase.setRoundOff(getNumeric(row.getCell(4)));
//                purchase.setInvoiceAmount(getNumeric(row.getCell(4)));
//                purchase.setPetrolPump(petrolPump);
//                purchase.setPurchaseRequestType(EfuelConstants.FUEL);
//                purchase.setFuelDetails(new HashSet<>());
//                purchaseMap.put(invoiceNo, purchase);
//            }
//
//            PurchaseFuelType fuel = new PurchaseFuelType();
//            fuel.setFuelType(getCellAsString.apply(row.getCell(6)));
//            fuel.setLitres(getNumeric(row.getCell(7)));
//            fuel.setBaseValue(getNumeric(row.getCell(8)));
//            fuel.setVat(getNumeric(row.getCell(9)));
//            fuel.setTcs(getNumeric(row.getCell(10)));
//            fuel.setAmount(getNumeric(row.getCell(11)));
//            fuel.setPurchaseDetails(purchase);
//
//            purchase.getFuelDetails().add(fuel);
//        }
//
//        // ===== 2️⃣ Non-Fuel Sheet (index 1) =====
//        Sheet nonFuelSheet = workbook.getSheetAt(1);
//        for (int i = 1; i <= nonFuelSheet.getLastRowNum(); i++) {
//            Row row = nonFuelSheet.getRow(i);
//            if (row == null) continue;
//
//            String invoiceNo = getCellAsString.apply(row.getCell(2));
//            if (invoiceNo.isEmpty()) continue;
////            Integer pumpId = (int) row.getCell(7).getNumericCellValue();
//            PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId)
//                    .orElseThrow(() -> new RuntimeException("Invalid Petrol Pump ID: " + petrolPumpId));
//
//
//            PurchaseDetails purchase = purchaseMap.get(invoiceNo);
//            if (purchase == null) {
//                purchase = new PurchaseDetails();
//                purchase.setVendorName(getCellAsString.apply(row.getCell(0)));
//                purchase.setInvoiceDate(getCellAsString.apply(row.getCell(1)));
//                purchase.setInvoiceNo(invoiceNo);
//                purchase.setDeliveryDate(getCellAsString.apply(row.getCell(3)));
//                purchase.setGrossAmount(getNumeric(row.getCell(4)));
//                purchase.setSchemaDiscount(getNumeric(row.getCell(5)));
//                purchase.setTaxableAmount(getNumeric(row.getCell(6)));
//                purchase.setPetrolPump(petrolPump);
//                purchase.setCgst(getNumeric(row.getCell(7)));
//                purchase.setSgst(getNumeric(row.getCell(8)));
//                purchase.setNetTotal(getNumeric(row.getCell(9)));
//                purchase.setRoundOff(getNumeric(row.getCell(10)));
//                purchase.setPurchaseRequestType(EfuelConstants.NON_FUEL);
//                purchase.setInvoiceAmount(getNumeric(row.getCell(11)));
//                purchase.setProductDetails(new HashSet<>());
//                purchaseMap.put(invoiceNo, purchase);
//            }
//
//            PurchaseProduct product = new PurchaseProduct();
//            product.setProductCategory(getCellAsString.apply(row.getCell(12)));
//            product.setProductType(getCellAsString.apply(row.getCell(13)));
//            product.setProductName(getCellAsString.apply(row.getCell(14)));
//            product.setUomQuantity(getNumeric(row.getCell(15)));
//            product.setPrice(getNumeric(row.getCell(16)));
//            product.setPurchaseDetails(purchase);
//
//            purchase.getProductDetails().add(product);
//        }
//
//        purchaseRepository.saveAll(purchaseMap.values());
//        workbook.close();
//        return "Uploaded " + purchaseMap.size() + " purchases successfully!";
//    }


//=======================================================================//


//@Override
//public String excelUploadPurchase(MultipartFile file, Integer petrolPumpId) throws IOException {
//    Workbook workbook = WorkbookFactory.create(file.getInputStream());
//    Map<String, PurchaseDetails> purchaseMap = new HashMap<>(); // Key: invoiceNo
//
//    // ===== Utility Method for Safe Cell Reading =====
//    Function<Cell, String> getCellAsString = cell -> {
//        if (cell == null) return "";
//        return switch (cell.getCellType()) {
//            case STRING -> cell.getStringCellValue().trim();
//            case NUMERIC -> {
//                if (DateUtil.isCellDateFormatted(cell)) {
//                    yield new SimpleDateFormat("dd-MM-yyyy").format(cell.getDateCellValue());
//                } else {
//                    yield String.valueOf((long) cell.getNumericCellValue());
//                }
//            }
//            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
//            case FORMULA -> cell.getCellFormula();
//            case BLANK -> "";
//            default -> cell.toString().trim();
//        };
//    };
//
//    // Improved numeric parser
//    Function<Cell, Double> getNumeric = cell -> {
//        if (cell == null) return 0.0;
//        try {
//            return switch (cell.getCellType()) {
//                case NUMERIC -> cell.getNumericCellValue();
//                case STRING -> Double.parseDouble(cell.getStringCellValue().trim());
//                case FORMULA -> cell.getNumericCellValue();
//                default -> 0.0;
//            };
//        } catch (Exception e) {
//            return 0.0;
//        }
//    };
//
//    // ===== 1️⃣ FUEL Sheet =====
//    Sheet fuelSheet = workbook.getSheet("FUEL");
//    for (int i = 1; i <= fuelSheet.getLastRowNum(); i++) {
//        Row row = fuelSheet.getRow(i);
//        if (row == null) continue;
//
//        String vendorName = getCellAsString.apply(row.getCell(0)); // Vendor Name
//        String invoiceDate = getCellAsString.apply(row.getCell(1)); // Invoice Date
//        String invoiceNo = getCellAsString.apply(row.getCell(2));   // Invoice No
//        String deliveryDate = getCellAsString.apply(row.getCell(3)); // Delivery Date
//        if (invoiceNo.isEmpty()) continue;
//
//        PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId)
//                .orElseThrow(() -> new RuntimeException("Invalid Petrol Pump ID: " + petrolPumpId));
//
//        PurchaseDetails purchase = purchaseMap.computeIfAbsent(invoiceNo, key -> {
//            PurchaseDetails pd = new PurchaseDetails();
//            pd.setVendorName(vendorName);
//            pd.setInvoiceDate(invoiceDate);
//            pd.setInvoiceNo(invoiceNo);
//            pd.setDeliveryDate(deliveryDate);
//            pd.setRoundOff(getNumeric.apply(row.getCell(24)));   // Round off
//            pd.setInvoiceAmount(getNumeric.apply(row.getCell(25))); // Total Amount
//            pd.setPetrolPump(petrolPump);
//            pd.setPurchaseRequestType(EfuelConstants.FUEL);
//            pd.setFuelDetails(new HashSet<>());
//            return pd;
//        });
//
//        // Each row contains multiple fuel types
//        String[] fuelTypes = {"MS", "XP95", "HSD", "XG"};
//        int[][] colIndexes = {
//                {4, 5, 6, 7, 8},    // MS: litres, base value, VAT, TCS, amount
//                {9, 10, 11, 12, 13},// XP95
//                {14, 15, 16, 17, 18},// HSD
//                {19, 20, 21, 22, 23} // XG
//        };
//
//        for (int j = 0; j < fuelTypes.length; j++) {
//            double litres = getNumeric.apply(row.getCell(colIndexes[j][0]));
//            double amount = getNumeric.apply(row.getCell(colIndexes[j][4]));
//            double baseValue = getNumeric.apply(row.getCell(colIndexes[j][1]));
//            double vat = getNumeric.apply(row.getCell(colIndexes[j][2]));
//            double tcs = getNumeric.apply(row.getCell(colIndexes[j][3]));
//            System.err.println("Litres: " + litres + ", Amount: " + amount + " for Fuel Type: " + fuelTypes[j]);
//            if (litres == 0 && amount == 0) continue;
//            PurchaseFuelType fuel = new PurchaseFuelType();
//            fuel.setFuelType(fuelTypes[j]);
//            fuel.setLitres(litres);
//            fuel.setBaseValue(baseValue);
//            fuel.setVat(vat);
//            fuel.setTcs(tcs);
//            fuel.setAmount(amount);
//            fuel.setPurchaseDetails(purchase);
//            purchase.getFuelDetails().add(fuel);
//        }
//    }
//
//    // ===== 2️⃣ NON-FUEL Sheet (LUBRICANT) =====
//    Sheet nonFuelSheet = workbook.getSheet("Non-Fuel");
//    for (int i = 1; i <= nonFuelSheet.getLastRowNum(); i++) {
//        Row row = nonFuelSheet.getRow(i);
//        if (row == null) continue;
//
//        String vendorName = getCellAsString.apply(row.getCell(0));
//        String invoiceDate = getCellAsString.apply(row.getCell(1));
//        String invoiceNo = getCellAsString.apply(row.getCell(2));
//        String deliveryDate = getCellAsString.apply(row.getCell(3));
//        if (invoiceNo.isEmpty()) continue;
//
//        PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId)
//                .orElseThrow(() -> new RuntimeException("Invalid Petrol Pump ID: " + petrolPumpId));
//
//        PurchaseDetails purchase = purchaseMap.computeIfAbsent(invoiceNo, key -> {
//            PurchaseDetails pd = new PurchaseDetails();
//            pd.setVendorName(vendorName);
//            pd.setInvoiceDate(invoiceDate);
//            pd.setInvoiceNo(invoiceNo);
//            pd.setDeliveryDate(deliveryDate);
//            pd.setGrossAmount(getNumeric.apply(row.getCell(4)));
//            pd.setSchemaDiscount(getNumeric.apply(row.getCell(5)));
//            pd.setTaxableAmount(getNumeric.apply(row.getCell(6)));
//            pd.setCgst(getNumeric.apply(row.getCell(7)));
//            pd.setSgst(getNumeric.apply(row.getCell(8)));
//            pd.setNetTotal(getNumeric.apply(row.getCell(9)));
//            pd.setRoundOff(getNumeric.apply(row.getCell(10)));
//            pd.setInvoiceAmount(getNumeric.apply(row.getCell(11)));
//            pd.setPetrolPump(petrolPump);
//            pd.setPurchaseRequestType(EfuelConstants.NON_FUEL);
//            pd.setProductDetails(new HashSet<>());
//            return pd;
//        });
//
//        // Product details start from column 12 onward
//        PurchaseProduct product = new PurchaseProduct();
//        product.setProductCategory(getCellAsString.apply(row.getCell(12)));
//        product.setProductType(getCellAsString.apply(row.getCell(13)));
//        product.setProductName(getCellAsString.apply(row.getCell(14)));
//        product.setUomQuantity(getNumeric.apply(row.getCell(15)));
//        product.setPrice(getNumeric.apply(row.getCell(16)));
//        product.setPurchaseDetails(purchase);
//
//        purchase.getProductDetails().add(product);
//    }
//
//    purchaseRepository.saveAll(purchaseMap.values());
//    workbook.close();
//    return "Uploaded " + purchaseMap.size() + " purchases successfully!";
//}


@Override
public String excelUploadPurchase(MultipartFile file, Integer petrolPumpId) throws IOException {
    Workbook workbook = WorkbookFactory.create(file.getInputStream());
    Map<String, PurchaseDetails> purchaseMap = new HashMap<>(); // Key: invoiceNo

    // ===== Utility for Safe Cell Reading =====
    Function<Cell, String> getCellAsString = cell -> {
        if (cell == null) return "";
        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue().trim();
            case NUMERIC -> {
                if (DateUtil.isCellDateFormatted(cell)) {
                    yield new SimpleDateFormat("dd-MM-yyyy").format(cell.getDateCellValue());
                } else {
                    yield String.valueOf((long) cell.getNumericCellValue());
                }
            }
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case FORMULA -> {
                try {
                    yield cell.getStringCellValue();
                } catch (Exception e) {
                    yield String.valueOf(cell.getNumericCellValue());
                }
            }
            case BLANK -> "";
            default -> cell.toString().trim();
        };
    };


    // Numeric parser
    Function<Cell, Double> getNumeric = cell -> {
        if (cell == null) return 0.0;
        try {
            return switch (cell.getCellType()) {
                case NUMERIC -> cell.getNumericCellValue();
                case STRING -> Double.parseDouble(cell.getStringCellValue().trim());
                case FORMULA -> cell.getNumericCellValue();
                default -> 0.0;
            };
        } catch (Exception e) {
            return 0.0;
        }
    };

    // ===== 1️⃣ FUEL Sheet =====
    Sheet fuelSheet = workbook.getSheet("FUEL");
    if (fuelSheet != null) {
        Row headerRow = fuelSheet.getRow(0);

        // Dynamically detect fuel types & column groups
        Map<String, List<Integer>> fuelTypeColumns = new LinkedHashMap<>();

        for (int col = 4; col < headerRow.getLastCellNum(); col++) {
            String header = getCellAsString.apply(headerRow.getCell(col)).trim();
            if (header.isEmpty()) continue;

            // Expect pattern like "MS Litre", "MS Base Value", etc.
            String[] parts = header.split(" ");
            if (parts.length > 1) {
                String fuelType = parts[0].trim();
                fuelTypeColumns.putIfAbsent(fuelType, new ArrayList<>());
                fuelTypeColumns.get(fuelType).add(col);
            }
        }

        // Find Round Off & Invoice Amount dynamically
        int roundOffCol = -1;
        int invoiceAmountCol = -1;
        for (int j = 0; j < headerRow.getLastCellNum(); j++) {
            String header = getCellAsString.apply(headerRow.getCell(j)).toLowerCase();
            System.err.println("Header: " + header);
            if (header.contains("round off")) {
                roundOffCol = j;
            }
        }

        for (int i = 1; i <= fuelSheet.getLastRowNum(); i++) {
            Row row = fuelSheet.getRow(i);
            if (row == null) continue;

            String vendorName = getCellAsString.apply(row.getCell(0));
            String invoiceDate = getCellAsString.apply(row.getCell(1));
            String invoiceNo = getCellAsString.apply(row.getCell(2));
            String deliveryDate = getCellAsString.apply(row.getCell(3));
            if (invoiceNo.isEmpty()) continue;

            PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId)
                    .orElseThrow(() -> new RuntimeException("Invalid Petrol Pump ID: " + petrolPumpId));

            int finalRoundOffCol = roundOffCol;
            int finalInvoiceAmountCol = finalRoundOffCol+1;

            double roundOffValue = getNumeric.apply(row.getCell(finalRoundOffCol));
            double invoiceAmountValue = getNumeric.apply(row.getCell(finalInvoiceAmountCol));
            System.err.println("Round off: "+ getNumeric.apply(row.getCell(finalRoundOffCol)));
            System.err.println("Invoice Amount: "+ getNumeric.apply(row.getCell(finalInvoiceAmountCol)));

            System.err.println("finalRoundOffCol: " + finalRoundOffCol + ", finalInvoiceAmountCol: " + finalInvoiceAmountCol);
            PurchaseDetails purchase = purchaseMap.computeIfAbsent(invoiceNo, key -> {
                PurchaseDetails pd = new PurchaseDetails();
                pd.setVendorName(vendorName);
                pd.setInvoiceDate(invoiceDate);
                pd.setInvoiceNo(invoiceNo);
                pd.setDeliveryDate(deliveryDate);
                pd.setRoundOff(roundOffValue);
                pd.setInvoiceAmount(invoiceAmountValue);
                pd.setPetrolPump(petrolPump);
                pd.setPurchaseRequestType(EfuelConstants.FUEL);
                pd.setFuelDetails(new HashSet<>());
                return pd;
            });

            // Loop through dynamically detected fuel types
            for (var entry : fuelTypeColumns.entrySet()) {
                String fuelType = entry.getKey();
                List<Integer> cols = entry.getValue();
                if (cols.size() < 5) continue; // Expecting litres, base, VAT, TCS, amount

                double litres = getNumeric.apply(row.getCell(cols.get(0)));
                double baseValue = getNumeric.apply(row.getCell(cols.get(1)));
                double vat = getNumeric.apply(row.getCell(cols.get(2)));
                double tcs = getNumeric.apply(row.getCell(cols.get(3)));
                double amount = getNumeric.apply(row.getCell(cols.get(4)));

                if (litres == 0 && amount == 0) continue;

                PurchaseFuelType fuel = new PurchaseFuelType();
                fuel.setFuelType(fuelType);
                fuel.setLitres(litres);
                fuel.setBaseValue(baseValue);
                fuel.setVat(vat);
                fuel.setTcs(tcs);
                fuel.setAmount(amount);
                fuel.setPurchaseDetails(purchase);
                purchase.getFuelDetails().add(fuel);
            }
        }
    }

    // ===== 2️⃣ NON-FUEL Sheet =====
    Sheet nonFuelSheet = workbook.getSheet("Non-Fuel");
    if (nonFuelSheet != null) {
        Row headerRow = nonFuelSheet.getRow(0);
        for (int i = 1; i <= nonFuelSheet.getLastRowNum(); i++) {
            Row row = nonFuelSheet.getRow(i);
            if (row == null) continue;

            String vendorName = getCellAsString.apply(row.getCell(0));
            String invoiceDate = getCellAsString.apply(row.getCell(1));
            String invoiceNo = getCellAsString.apply(row.getCell(2));
            String deliveryDate = getCellAsString.apply(row.getCell(3));
            if (invoiceNo.isEmpty()) continue;

            PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId)
                    .orElseThrow(() -> new RuntimeException("Invalid Petrol Pump ID: " + petrolPumpId));

            PurchaseDetails purchase = purchaseMap.computeIfAbsent(invoiceNo, key -> {
                PurchaseDetails pd = new PurchaseDetails();
                pd.setVendorName(vendorName);
                pd.setInvoiceDate(invoiceDate);
                pd.setInvoiceNo(invoiceNo);
                pd.setDeliveryDate(deliveryDate);
                pd.setGrossAmount(getNumeric.apply(row.getCell(4)));
                pd.setSchemaDiscount(getNumeric.apply(row.getCell(5)));
                pd.setTaxableAmount(getNumeric.apply(row.getCell(6)));
                pd.setCgst(getNumeric.apply(row.getCell(7)));
                pd.setSgst(getNumeric.apply(row.getCell(8)));
                pd.setNetTotal(getNumeric.apply(row.getCell(9)));
                pd.setRoundOff(getNumeric.apply(row.getCell(10)));
                pd.setInvoiceAmount(getNumeric.apply(row.getCell(11)));
                pd.setPetrolPump(petrolPump);
                pd.setPurchaseRequestType(EfuelConstants.NON_FUEL);
                pd.setProductDetails(new HashSet<>());
                return pd;
            });

            PurchaseProduct product = new PurchaseProduct();
            product.setProductCategory(getCellAsString.apply(row.getCell(12)));
            product.setProductType(getCellAsString.apply(row.getCell(13)));
            product.setProductName(getCellAsString.apply(row.getCell(14)));
            product.setUomQuantity(getNumeric.apply(row.getCell(15)));
            product.setPrice(getNumeric.apply(row.getCell(16)));
            product.setPurchaseDetails(purchase);
            purchase.getProductDetails().add(product);
        }
    }

    purchaseRepository.saveAll(purchaseMap.values());
    workbook.close();
    return "Uploaded " + purchaseMap.size() + " purchases successfully!";
}



    // ===== Helper Method for Numeric Extraction =====
    private Double getNumeric(Cell cell) {
        if (cell == null) return 0.0;
        return switch (cell.getCellType()) {
            case NUMERIC -> cell.getNumericCellValue();
            case STRING -> {
                try {
                    yield Double.parseDouble(cell.getStringCellValue().trim());
                } catch (NumberFormatException e) {
                    yield 0.0;
                }
            }
            default -> 0.0;
        };
    }



}
