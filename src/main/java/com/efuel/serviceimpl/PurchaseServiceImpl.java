package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.MonthlyPurchaseResponse;
import com.efuel.response.PurchaseListResponse;
import com.efuel.service.PurchaseService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
public class PurchaseServiceImpl implements PurchaseService {
    private final PurchaseRepository purchaseRepository;
    private final PurchaseFuelTypeRepository purchaseFuelTypeRepository;
    private final PetrolPumpRepository petrolPumpRepository;
    private final PurchaseProductRepository purchaseProductRepository;
    private final DropDownRepository dropDownRepository;

    @Value("${shift.upload.path}")
    private String uploadPath;

    @Override
    public String saveFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf) {
        try {
            if (purchaseRepository.existsByInvoiceNo(fuelData.getInvoiceNo())) {
                throw new RuntimeException("Invoice number already exists. Please use a unique invoice number.");
            }
            if (invoicePdf != null && !invoicePdf.isEmpty()) {
                File directory = new File(uploadPath);
                if (!directory.exists()) {
                    directory.mkdirs();
                }

                String storedFileName = EfuelUtil.saveFiles(directory, invoicePdf);
                fuelData.setInvoicePdf(storedFileName);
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
            purchase.setRoundOff(fuelData.getRoundOff());
            purchase.setPurchaseRequestType(EfuelConstants.FUEL);
            purchase.setPetrolPump(pump);
            PurchaseDetails savedPurchase = purchaseRepository.save(purchase);
            if (fuelData.getFuelTypes() != null && !fuelData.getFuelTypes().isEmpty()) {
                validateUniqueFuelTypes(fuelData.getFuelTypes());

                for (FuelTypeInput typeInput : fuelData.getFuelTypes()) {
                    PurchaseFuelType typeEntity = new PurchaseFuelType();
                    typeEntity.setPurchaseDetails(savedPurchase);
                    typeEntity.setFuelType(typeInput.getFuelType());
                    typeEntity.setLitres(typeInput.getLitres());
                    typeEntity.setBaseValue(typeInput.getBaseValue());
                    typeEntity.setVat(typeInput.getVat());
                    typeEntity.setTcs(typeInput.getTcs());
                    typeEntity.setAmount(typeInput.getAmount());
                    purchaseFuelTypeRepository.save(typeEntity);
                }
            }

            return "Fuel purchase saved successfully.";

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


    @Override
    public String saveNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf) {
        try {

            if (purchaseRepository.existsByInvoiceNo(fuelData.getInvoiceNo())) {
                throw new RuntimeException("Invoice number already exists. Please use a unique invoice number.");
            }

            if (invoicePdf != null && !invoicePdf.isEmpty()) {
                File directory = new File(uploadPath);
                if (!directory.exists()) {
                    directory.mkdirs();
                }

                String storedFileName = EfuelUtil.saveFiles(directory, invoicePdf);
                fuelData.setInvoicePdf(storedFileName);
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
                for (ProductInput input : fuelData.getProductInputs()) {
                    PurchaseProduct product = new PurchaseProduct();
                    product.setPurchaseDetails(savedPurchase);
                    product.setProductName(input.getProductName());
                    product.setProductCategory(input.getProductCategory());
                    product.setProductType(input.getProductType());
                    product.setPrice(input.getPrice());
                    product.setUomQuantity(input.getUomQuantity());
                    purchaseProductRepository.save(product);
                }
            }

            return "Non-fuel purchase saved successfully.";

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

    @Override
    public List<MonthlyPurchaseResponse> getMonthlyPurchases() {
        List<PurchaseDetails> allPurchases = purchaseRepository.findAll();
        Map<String, List<PurchaseListResponse>> groupedPurchases = new HashMap<>();

        for (PurchaseDetails purchase : allPurchases) {
            String month = purchase.getCreatedTime()
                    .getMonth()
                    .getDisplayName(TextStyle.FULL, Locale.ENGLISH); // Gives "April"
            String monthYear = month + "-" + purchase.getCreatedTime().getYear();

            PurchaseListResponse purchaseListInput = new PurchaseListResponse(
                    purchase.getVendorName(),
                    purchase.getCreatedTime(),
                    purchase.getInvoiceNo(),
                    purchase.getId(),
                    purchase.getPurchaseRequestType()
            );

            groupedPurchases
                    .computeIfAbsent(monthYear, k -> new ArrayList<>())
                    .add(purchaseListInput);
        }

        List<MonthlyPurchaseResponse> monthlyPurchases = new ArrayList<>();
        for (Map.Entry<String, List<PurchaseListResponse>> entry : groupedPurchases.entrySet()) {
            monthlyPurchases.add(new MonthlyPurchaseResponse(entry.getKey(), entry.getValue()));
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
    public List<Map<String, Object>> getFuelPurchaseDetailsByPurchaseIdAndType(Integer purchaseId, String purchaseReqType) {
        log.info("Fetching PurchaseDetails for ID: {}, Type: {}", purchaseId, purchaseReqType);

        List<PurchaseDetails> purchaseDetailsList =
                purchaseRepository.findByIdAndPurchaseRequestType(purchaseId, purchaseReqType);

        if (purchaseDetailsList.isEmpty()) {
            log.warn("No matching records found.");
            return Collections.emptyList();
        }

        Map<String, Object> responseMap = new LinkedHashMap<>();
        PurchaseDetails sample = purchaseDetailsList.get(0);

        responseMap.put(EfuelConstants.PETROL_PUMP_ID, sample.getPetrolPump().getId());
        responseMap.put(EfuelConstants.INVOICE_PDF, sample.getInvoicePdf());

        if (purchaseReqType.equalsIgnoreCase(EfuelConstants.FUEL)) {
            Map<String, Object> fuelData = new LinkedHashMap<>();
            fuelData.put(EfuelConstants.VENDOR_NAME, sample.getVendorName());
            fuelData.put(EfuelConstants.INVOICE_DATE, sample.getInvoiceDate());
            fuelData.put(EfuelConstants.DELIVERY_DATE, sample.getDeliveryDate());
            fuelData.put(EfuelConstants.INVOICE_NO, sample.getInvoiceNo());
            fuelData.put(EfuelConstants.ROUNDOFF, sample.getRoundOff());
            fuelData.put(EfuelConstants.PURCHASE_ID, sample.getId());

            responseMap.put(EfuelConstants.FUEL_DATA, fuelData);

            List<Map<String, Object>> fuelTypes = sample.getFuelDetails().stream().map(fuel -> {
                Map<String, Object> map = new LinkedHashMap<>();
                map.put(EfuelConstants.ID, fuel.getId());
                map.put(EfuelConstants.FUEL_TYPE, fuel.getFuelType());
                map.put(EfuelConstants.LITRES, fuel.getLitres());
                map.put(EfuelConstants.BASE_VALUE, fuel.getBaseValue());
                map.put(EfuelConstants.VAT, fuel.getVat());
                map.put(EfuelConstants.TCS, fuel.getTcs());
                map.put(EfuelConstants.AMOUNT, fuel.getAmount());
                return map;
            }).collect(Collectors.toList());

            responseMap.put(EfuelConstants.FUEL_TYPES, fuelTypes);

        } else if (purchaseReqType.equalsIgnoreCase(EfuelConstants.NON_FUEL) || purchaseReqType.equalsIgnoreCase("Nonfuel")) {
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
            List<Map<String, Object>> products = sample.getProductDetails().stream().map(prod -> {
                Map<String, Object> map = new LinkedHashMap<>();
                map.put(EfuelConstants.ID, prod.getId());
                map.put(EfuelConstants.PRODUCT_CATEGORY, prod.getProductCategory());
                map.put(EfuelConstants.PRODUCT_TYPE, prod.getProductType());
                map.put(EfuelConstants.PRODUCT_NAME, prod.getProductName());
                map.put(EfuelConstants.PRICE, prod.getPrice());
                map.put(EfuelConstants.UOMQUANTITY, prod.getUomQuantity());
                return map;
            }).collect(Collectors.toList());

            responseMap.put(EfuelConstants.PRODUCT_DETAILS, products);
        }

        return List.of(responseMap);
    }

    public String updateFuelPurchase(FuelPurchaseInput fuelData, MultipartFile invoicePdf) throws IOException {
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

        if (invoicePdf != null && !invoicePdf.isEmpty()) {
            File directory = new File(uploadPath);
            if (!directory.exists()) {
                directory.mkdirs();
            }

            String storedFileName = EfuelUtil.saveFiles(directory, invoicePdf);
            String fullPath = uploadPath + File.separator + storedFileName;
            purchase.setInvoicePdf(fullPath);
        }
        List<PurchaseFuelType> updatedFuelTypes = new ArrayList<>();
        for (FuelTypeInput fuelInput : fuelData.getFuelTypes()) {
            PurchaseFuelType fuelType = purchaseFuelTypeRepository.findById(fuelInput.getId())
                    .orElseThrow(() -> new RuntimeException("FuelType not found: " + fuelInput.getId()));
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
    public String updateNonFuelPurchase(NonFuelPurchaseInput fuelData, MultipartFile invoicePdf) throws IOException {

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
            File directory = new File(uploadPath);
            if (!directory.exists()) {
                directory.mkdirs();
            }

            String storedFileName = EfuelUtil.saveFiles(directory, invoicePdf);
            String fullPath = uploadPath + File.separator + storedFileName;
            purchase.setInvoicePdf(fullPath);
        }
        List<PurchaseProduct> updatedPurchaseProduct = new ArrayList<>();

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


}
