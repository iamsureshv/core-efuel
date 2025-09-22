package com.efuel.controller;

import com.amazonaws.services.ec2.model.Purchase;
import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.PurchaseDetails;
import com.efuel.response.MonthlyPurchaseResponse;
import com.efuel.service.PurchaseService;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.Resource;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/efuel/purchase")
@Slf4j
@RequiredArgsConstructor
public class PurchaseController {
    private final PurchaseService purchaseService;

    @PostMapping(value = "/fuelpurchase", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> addFuelPurchase(
            @RequestParam Integer petrolPumpId,
            @RequestPart("fuelData") String fuelDataJson,
            @RequestPart("fuelTypes") String fuelTypesJson,
            @RequestPart(value = "invoicePdf", required = false) MultipartFile invoicePdf
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));

            FuelPurchaseInput fuelData = objectMapper.readValue(fuelDataJson, FuelPurchaseInput.class);
            List<FuelTypeInput> fuelTypes = Arrays.asList(
                    objectMapper.readValue(fuelTypesJson, FuelTypeInput[].class)
            );
            fuelData.setFuelTypes(fuelTypes);
            fuelData.setPetrolPumpId(petrolPumpId);

            String response = purchaseService.saveFuelPurchase(fuelData, invoicePdf);
            return ResponseEntity.ok(Collections.singletonMap("message", response));

        } catch (RuntimeException e) {
            String message = e.getMessage();
            if ("Invoice number already exists. Please use a unique invoice number.".equals(message) ||
                    message.startsWith("Petrol Pump not found")) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Collections.singletonMap("error", message));
            }
            log.error("Unexpected runtime exception", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Unexpected error: " + e.getMessage()));
        } catch (Exception e) {
            log.error("Error adding fuel purchase", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to add fuel purchase"));
        }
    }


    @PostMapping(value = "/nonfuelpurchase", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> addNonFuelPurchase(
            @RequestParam Integer petrolPumpId,
            @RequestPart("nonFuelData") String nonFuelDataJson,
            @RequestPart("products") String nonFuelTypesJson,
            @RequestPart(value = "invoicePdf", required = false) MultipartFile invoicePdf
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));

            NonFuelPurchaseInput fuelData = objectMapper.readValue(nonFuelDataJson, NonFuelPurchaseInput.class);
            List<ProductInput> productInputs = Arrays.asList(
                    objectMapper.readValue(nonFuelTypesJson, ProductInput[].class)
            );
            fuelData.setProductInputs(productInputs);
            fuelData.setPetrolPumpId(petrolPumpId);

            String response = purchaseService.saveNonFuelPurchase(fuelData, invoicePdf);
            return ResponseEntity.ok(Collections.singletonMap("message", response));

        } catch (RuntimeException | JsonProcessingException e) {
            String message = e.getMessage();
            if ("Invoice number already exists. Please use a unique invoice number.".equals(message) ||
                    message.startsWith("Petrol Pump not found")) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Collections.singletonMap(EfuelConstants.ERROR, message));
            }

            log.error("Unexpected runtime exception", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.ERROR, "Unexpected error: " + e.getMessage()));
        }

    }


    @GetMapping("/purchaselist")
    public ResponseEntity<List<MonthlyPurchaseResponse>> getMonthlyPurchaseList(@RequestParam Integer petrolPumpId) {
        List<MonthlyPurchaseResponse> response = purchaseService.getMonthlyPurchases(petrolPumpId);
        return ResponseEntity.ok(response);
    }


    @GetMapping("/getpurchase")
    public ResponseEntity<?> getFuelPurchaseDetailsByIdAndType(
            @RequestParam Integer purchaseId,
            @RequestParam(required = false) String purchaseReqType) {
        try {
            if (purchaseReqType == null || purchaseReqType.trim().isEmpty()) {
                return ResponseEntity.badRequest()
                        .body(Collections.singletonMap("error", "purchaseReqType must not be null or empty"));
            }

            List<Map<String, Object>> response = purchaseService.getFuelPurchaseDetailsByPurchaseIdAndType(
                    purchaseId, purchaseReqType.trim());

            if (response.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Collections.singletonMap("message", "No matching records found"));
            }

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            log.error("Error fetching purchase details", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to fetch fuel purchase details"));
        }
    }

//    @GetMapping("/{folderName}/{fileName}")
//    public ResponseEntity<?> getFile(@RequestParam String folderName, @RequestParam String fileName) {
//        return purchaseService.fetchImage(folderName, fileName);
//    }

//    @GetMapping("/{folderName}/{fileName}")
//    public ResponseEntity<?> getImage(
//            @PathVariable String folderName,
//            @PathVariable String fileName,
//            HttpServletResponse response
//    ) {
//        try {
//            Resource image = purchaseService.fetchImage(folderName, fileName);
//
//            String contentType = Files.probeContentType(image.getFile().toPath());
//            if (contentType == null) {
//                contentType = "application/octet-stream";
//            }
//
//            return ResponseEntity.ok()
//                    .contentType(MediaType.parseMediaType(contentType))
//                    .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + fileName + "\"")
//                    .body(image);
//
//        } catch (IllegalArgumentException e) {
//            return ResponseEntity.badRequest().body(Map.of());
//        } catch (IOException e) {
//            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of()
//            );
//        } catch (RuntimeException e) {
//            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of()
//            );
//        } catch (Exception e) {
//            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of()
//            );
//        }
//    }

    @PutMapping(value = "/updatefuelpurchase", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> updateFuelPurchase(
            @RequestPart("fuelData") String fuelDataJson,
            @RequestPart("fuelTypes") String fuelTypesJson,
            @RequestPart(value = "invoicePdf", required = false) MultipartFile invoicePdf
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));
            FuelPurchaseInput fuelData = objectMapper.readValue(fuelDataJson, FuelPurchaseInput.class);
            List<FuelTypeInput> fuelTypes = Arrays.asList(
                    objectMapper.readValue(fuelTypesJson, FuelTypeInput[].class)
            );
            fuelData.setFuelTypes(fuelTypes);
            String response = purchaseService.updateFuelPurchase(fuelData, invoicePdf);
            return ResponseEntity.ok(Collections.singletonMap("message", response));

        } catch (Exception e) {
            log.error("Error updating fuel purchase", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", e.getMessage()));
        }
    }

    @PutMapping(value = "/updatenonfuelpurchase", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> updateNonFuelPurchase(
            @RequestPart("nonFuelData") String nonFuelDataJson,
            @RequestPart("products") String nonFuelTypesJson,
            @RequestPart(value = "invoicePdf", required = false) MultipartFile invoicePdf
    ) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.findAndRegisterModules();
            objectMapper.registerModule(new JavaTimeModule());
            objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
            objectMapper.setDateFormat(new SimpleDateFormat("dd-MM-yyyy"));

            NonFuelPurchaseInput fuelData = objectMapper.readValue(nonFuelDataJson, NonFuelPurchaseInput.class);
            List<ProductInput> productInputs = Arrays.asList(
                    objectMapper.readValue(nonFuelTypesJson, ProductInput[].class)
            );
            fuelData.setProductInputs(productInputs);

            String response = purchaseService.updateNonFuelPurchase(fuelData, invoicePdf);
            return ResponseEntity.ok(Collections.singletonMap("message", response));
        } catch (Exception e) {
            log.error("Error adding non-fuel purchase", e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", e.getMessage()));
        }
    }

    @GetMapping("/download")
    public ResponseEntity<?> downloadPurchasesExcel(
            @RequestParam("startDate") String startDateStr,
            @RequestParam("endDate") String endDateStr,
            @RequestParam(value = "petrolPumpId", required = false) Integer petrolPumpId
    ) throws IOException {
        try {
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

            startDateStr = startDateStr.trim();
            endDateStr = endDateStr.trim();

            LocalDate startDate = LocalDate.parse(startDateStr, formatter);
            LocalDate endDate = LocalDate.parse(endDateStr, formatter);

            List<PurchaseDetails> purchases = purchaseService.getPurchasesBetweenDatesAndPump(startDate, endDate, petrolPumpId);
            byte[] excelFile = purchaseService.generateExcel(purchases);

            ByteArrayResource resource = new ByteArrayResource(excelFile);

            return ResponseEntity.ok()
                    .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=purchase_register.xlsx")
                    .contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                    .body(resource);
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_PURCHASE_DATA_AVAILABLE_TO_GENERATE_THE_REPORT)){
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }





}
