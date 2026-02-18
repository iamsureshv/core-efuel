package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.StockService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class StockServiceImpl implements StockService {

    private final FuelStockRepository fuelStockRepository;
    private final NonFuelStockRepository nonFuelStockRepository;
    private final FuelStockLogRepository fuelStockLogRepository;
    private final NozzleRepository nozzleRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final SalesCalculationRepository salesCalculationRepository;
    private final SaleRepository saleRepository;
    private final UploadImageHelper uploadImageHelper;
    private final UserRepository userRepository;
    private final DipRepository dipRepository;
    private final TankRepository tankRepository;
    private final SaleCalculationRepository saleCalculationRepository;
    private final PaymentRepository paymentRepository;
    private final ExpenseRepository expenseRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;
    private final PetrolPumpRepository petrolPumpRepository;
    private final FuelDetailsTableRepository fuelDetailsTableRepository;
    @Value("${shift.upload.path}")
    private String uploadPath;


//    @Override
//    public Map<String, Object> getFuelStock(Integer petrolPumpId) {
//        try {
//            if (petrolPumpId == null){
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//            List<FuelStockResponse> responses = fuelStockRepository.getAllFuelStock(petrolPumpId);
//            if (CollectionUtils.isNotEmpty(responses)){
//                return Map.of(EfuelConstants.MESSAGE, "All fuel stock list", "Fuel_stock_list", responses);
//            }
//            throw new RuntimeException("Fuel stock data not available");
//        }catch (Exception e){
//            log.error("Error on fetching data for fuel stock {} :",e.getMessage());
//            throw e;
//        }
//    }

    @Override
    public Map<String, Object> getFuelStock(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null || petrolPumpId <= 0) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            System.err.println("Fetching fuel stock for petrolPumpId: " + petrolPumpId);

            List<Object[]> results = fuelStockRepository.getAllFuelStock(petrolPumpId);

            System.err.println("Petrol Pump ID: " + petrolPumpId + ", Results Count: " + (results != null ? results.size() : "null"));

            if (CollectionUtils.isEmpty(results)) {
                throw new RuntimeException("Fuel stock data not available for petrolPumpId: " + petrolPumpId);
            }

            List<FuelStockResponse> responses = results.stream().map(row -> FuelStockResponse.builder()
                    .id(((Number) row[0]).intValue())
                    .fuelType((String) row[1])
                    .tankCapacity(((Number) row[2]).doubleValue())
                    .currentStock(row[3] != null ? ((Number) row[3]).doubleValue() : 0.0)
                    .openingStock(row[4] != null ? ((Number) row[4]).doubleValue() : 0.0)
                    .closingStock(row[5] != null ? ((Number) row[5]).doubleValue() : 0.0)
                    .petrolPumpId(((Number) row[6]).intValue())
                    .tank(((Number) row[7]).intValue())
                    .uom((String) row[8])
                    .build()
            ).toList();

            log.info("Fetched {} fuel stock records for petrolPumpId {}", responses.size(), petrolPumpId);
            return Map.of(
                    EfuelConstants.MESSAGE, "All fuel stock list retrieved successfully",
                    "Fuel_stock_list", responses,
                    EfuelConstants.STATUS, "success"
            );

        } catch (Exception e) {
//            log.error("Error fetching fuel stock for petrolPumpId {}: {}", petrolPumpId, e.getMessage(), e);
            e.printStackTrace();
            return Map.of(
                    EfuelConstants.MESSAGE, "Failed to fetch fuel stock data: " + e.getMessage(),
                    EfuelConstants.STATUS, "error"
            );
        }

    }


    @Override
    public Map<String, Object> getAllNonFuelStock(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelStockResponse> responses = nonFuelStockRepository.getAllNonFuelStock(petrolPumpId);
            if (CollectionUtils.isEmpty(responses)) {
                throw new RuntimeException("Fuel stock data not available");
            }

            Map<String, Map<String, List<NonFuelProductResponse>>> groupedMap = responses.stream()
                    .collect(Collectors.groupingBy(
                            NonFuelStockResponse::getProductCategory,
                            Collectors.groupingBy(
                                    NonFuelStockResponse::getProductType,
                                    Collectors.mapping(response -> new NonFuelProductResponse(
                                            response.getId(),
                                            response.getProductName(),
                                            response.getProductCategory(),
                                            response.getProductType(),
                                            response.getQuantity(),
                                            response.getExpiryDay(),
                                            response.getPrice()
                                    ), Collectors.toList())
                            )
                    ));

            List<NonFuelStockCategory> categoryGroupList = groupedMap.entrySet().stream()
                    .map(categoryEntry -> {
                        String category = categoryEntry.getKey();
                        List<NonFuelProductTypeGroup> productTypes = categoryEntry.getValue().entrySet().stream()
                                .map(typeEntry -> new NonFuelProductTypeGroup(typeEntry.getKey(), typeEntry.getValue()))
                                .collect(Collectors.toList());
                        return new NonFuelStockCategory(category, productTypes);
                    })
                    .toList();

            return Map.of(
                    EfuelConstants.MESSAGE, "All non fuel stock list",
                    "Non_Fuel_stock_list", categoryGroupList
            );

        } catch (Exception e) {
            log.error("Error on fetching data for non fuel stock {} :", e.getMessage());
            throw e;
        }
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> createFuelStock(FuelStockInput fuelStockInput) {
        try {
            if (isValidFuelStockInput(fuelStockInput)){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            FuelStock oldFuelStock = fuelStockRepository.findByFuelTypeAndTankNumberAndPetrolPumpId(fuelStockInput.getFuelType(), fuelStockInput.getTankNumber(), fuelStockInput.getPetrolPumpId()).orElse(null);
            if (oldFuelStock != null){
                throw new RuntimeException("Stock is already available for this tank no "+fuelStockInput.getTankNumber()+" and fuel type "+fuelStockInput.getFuelType());
            }

            FuelStock tankAlreadyUsed = fuelStockRepository
                    .findByTankNumberAndPetrolPumpId(
                            fuelStockInput.getTankNumber(),
                            fuelStockInput.getPetrolPumpId()
                    ).orElse(null);

            if (tankAlreadyUsed != null) {
                throw new RuntimeException("Tank no " + fuelStockInput.getTankNumber()
                        + " is already assigned to fuel type "
                        + tankAlreadyUsed.getFuelType());
            }
                FuelStock newFuelStock = FuelStock.builder()
                        .fuelType(fuelStockInput.getFuelType())
                        .tankCapacity(fuelStockInput.getTankCapacity())
                        .petrolPumpId(fuelStockInput.getPetrolPumpId())
                        .tankNumber(fuelStockInput.getTankNumber())
                        .currentStock(fuelStockInput.getCurrentStock())
                        .status(EfuelConstants.STATUS_ACTIVE)
                        .build();
                FuelStock saveFuelStock = fuelStockRepository.save(newFuelStock);
                FuelStockLog fuelStockLog = new FuelStockLog();
                fuelStockLog.setCurrentStock(fuelStockInput.getCurrentStock());
                fuelStockLog.setOpeningStock(fuelStockInput.getOpeningStock());
                fuelStockLog.setTankNumber(saveFuelStock.getTankNumber());
                fuelStockLog.setFuelStockId(saveFuelStock.getId());
                fuelStockLogRepository.save(fuelStockLog);
                Tank tank = new Tank();
                tank.setTankCapacity(saveFuelStock.getTankCapacity());
                tank.setPetrolPumpId(saveFuelStock.getPetrolPumpId());
                tank.setFuelType(saveFuelStock.getFuelType());
                tank.setTankNumber(saveFuelStock.getTankNumber());
                tankRepository.save(tank);
                return Map.of(EfuelConstants.MESSAGE,"Fuel stock added successfully");
        } catch (Exception e) {
            log.error("Error on adding stock for non fuel {} :", e.getMessage());
            throw new RuntimeException(e.getMessage());
        }
    }

    @Override
    @Transactional(rollbackOn = Exception.class)
    public Map<String, Object> updateFuelStock(FuelStockInput fuelStockInput) {
        try {
            if (fuelStockInput.getId() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            FuelStock fuelStock = fuelStockRepository.findById(fuelStockInput.getId())
                    .orElseThrow(() -> new RuntimeException("Stock not found"));

            FuelStockLog fuelStockLog = fuelStockLogRepository.findByFuelStockId(fuelStock.getId())
                    .orElseThrow(() -> new RuntimeException("Stock log not found"));

            // Get new values (if provided) otherwise fallback to old
            String newFuelType = Optional.ofNullable(fuelStockInput.getFuelType()).orElse(fuelStock.getFuelType());
            Integer newTankNumber = Optional.ofNullable(fuelStockInput.getTankNumber()).orElse(fuelStock.getTankNumber());

            // Check 1: Same fuelType + same tankNumber already exists (different record)
            Optional<FuelStock> sameFuelAndTank = fuelStockRepository
                    .findByFuelTypeAndTankNumberAndPetrolPumpId(newFuelType, newTankNumber, fuelStock.getPetrolPumpId());

            if (sameFuelAndTank.isPresent() && !sameFuelAndTank.get().getId().equals(fuelStock.getId())) {
                throw new RuntimeException("Stock already exists for tank no "
                        + newTankNumber + " and fuel type " + newFuelType);
            }

            // Check 2: Same tankNumber assigned to another fuelType
            Optional<FuelStock> tankAlreadyUsed = fuelStockRepository
                    .findByTankNumberAndPetrolPumpId(newTankNumber, fuelStock.getPetrolPumpId());

            if (tankAlreadyUsed.isPresent() && !tankAlreadyUsed.get().getId().equals(fuelStock.getId())) {
                throw new RuntimeException("Tank no " + newTankNumber
                        + " is already assigned to fuel type " + tankAlreadyUsed.get().getFuelType());
            }

            // Update fuelStock fields
            Optional.ofNullable(fuelStockInput.getFuelType()).ifPresent(fuelStock::setFuelType);
            Optional.ofNullable(fuelStockInput.getTankCapacity()).ifPresent(fuelStock::setTankCapacity);
            Optional.ofNullable(fuelStockInput.getTankNumber()).ifPresent(fuelStock::setTankNumber);

            fuelStockRepository.save(fuelStock);

            // Update log fields
            Optional.ofNullable(fuelStockInput.getCurrentStock()).ifPresent(fuelStockLog::setCurrentStock);
            fuelStockLogRepository.save(fuelStockLog);

            return Map.of(EfuelConstants.MESSAGE, "Fuel stock updated successfully");

        } catch (Exception e) {
            log.error("Error on updating stock for fuel: {}", e.getMessage());
            throw new RuntimeException(e.getMessage());
        }
    }


    @Override
    public Map<String, Object> createNonFuelStock(NonFuelStockInput nonFuelStockInput) {
        try {
            if (isValidNonFuelStockInput(nonFuelStockInput)){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            NonFuelStock oldFuelStock = nonFuelStockRepository. findByProductNameAndPetrolPumpId(nonFuelStockInput.getProductName(), nonFuelStockInput.getPetrolPumpId());
            if (oldFuelStock == null){
                NonFuelStock newNonFuelStock = NonFuelStock.builder()
                        .price(nonFuelStockInput.getPrice())
                        .petrolPumpId(nonFuelStockInput.getPetrolPumpId())
                        .productCategory(nonFuelStockInput.getCategory())
                        .productType(nonFuelStockInput.getProductType())
                        .productName(nonFuelStockInput.getProductName())
                        .quantity(nonFuelStockInput.getQuantity())
                        .expiryDay(nonFuelStockInput.getExpirationDate())
                        .status(EfuelConstants.STATUS_ACTIVE)
                        .build();
                nonFuelStockRepository.save(newNonFuelStock);
                return Map.of(EfuelConstants.MESSAGE, "Non-fuel stock added successfully");
            }else {
                oldFuelStock.setQuantity(oldFuelStock.getQuantity()+ nonFuelStockInput.getQuantity());
                oldFuelStock.setPrice(nonFuelStockInput.getPrice());
                oldFuelStock.setExpiryDay(nonFuelStockInput.getExpirationDate());
                nonFuelStockRepository.save(oldFuelStock);
                return Map.of(EfuelConstants.MESSAGE, "The stock details are already available for this product, so the quantity has been updated successfully");
            }

        }catch (Exception e){
            log.error("Error on adding stock for non-fuel {} :", e.getMessage());
            throw new RuntimeException(e);
        }
    }

    private static boolean isValidNonFuelStockInput(NonFuelStockInput nonFuelStockInput) {
        return nonFuelStockInput == null || nonFuelStockInput.getCategory() == null || nonFuelStockInput.getProductType() == null || nonFuelStockInput.getProductName() == null || nonFuelStockInput.getQuantity() == null || nonFuelStockInput.getPrice() == null || nonFuelStockInput.getExpirationDate() == null;
    }

    private static boolean isValidFuelStockInput(FuelStockInput fuelStockInput) {
        return fuelStockInput == null || fuelStockInput.getFuelType() == null || fuelStockInput.getCurrentStock() == null || fuelStockInput.getTankCapacity() == null || fuelStockInput.getPetrolPumpId() == null;
    }

    @Override
    public Map<String, Object> updateNonFuelStock(NonFuelStockInput nonFuelStockInput) {
        try {
            if (nonFuelStockInput.getId() == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            NonFuelStock nonFuelStock = nonFuelStockRepository.findById(nonFuelStockInput.getId()).orElseThrow(() ->new RuntimeException("Stock details not available"));

            Optional.ofNullable(nonFuelStockInput.getCategory()).ifPresent(nonFuelStock::setProductCategory);
            Optional.ofNullable(nonFuelStockInput.getProductName()).ifPresent(nonFuelStock::setProductName);
            Optional.ofNullable(nonFuelStockInput.getProductType()).ifPresent(nonFuelStock::setProductType);
            Optional.ofNullable(nonFuelStockInput.getPrice()).ifPresent(nonFuelStock::setPrice);
            Optional.ofNullable(nonFuelStockInput.getExpirationDate()).ifPresent(nonFuelStock::setExpiryDay);
            Optional.ofNullable(nonFuelStockInput.getQuantity()).ifPresent(nonFuelStock::setQuantity);
            nonFuelStockRepository.save(nonFuelStock);
            return Map.of(EfuelConstants.MESSAGE, "stock updated successfully");
        } catch (Exception e) {
            log.error("Error on updating stock for non-fuel {} :", e.getMessage());
            throw new RuntimeException(e);
        }
    }

    @Override
    public Map<String, Object> inActiveStock(Integer id, String stockType) {
        try {
            if (id == null || stockType == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            if (stockType.equalsIgnoreCase(EfuelConstants.FUEL)){
                FuelStock oldFuelStock = fuelStockRepository.findById(id).orElse(null);
                if (oldFuelStock == null){
                    return Map.of(EfuelConstants.MESSAGE, "fuel stock not found");
                }
                // soft delete by changing status to inactive
                oldFuelStock.setStatus(EfuelConstants.STATUS_INACTIVE);
                fuelStockRepository.save(oldFuelStock);
                return Map.of(EfuelConstants.MESSAGE, "Fuel stock has been successfully removed");
            }
            if (stockType.equalsIgnoreCase(EfuelConstants.NON_FUEL)){
                NonFuelStock oldNonFuelStock = nonFuelStockRepository.findById(id).orElse(null);
                if (oldNonFuelStock == null){
                    return Map.of(EfuelConstants.MESSAGE, "non-fuel stock not found");
                }
                // soft delete by changing status to inactive
                oldNonFuelStock.setStatus(EfuelConstants.STATUS_INACTIVE);
                nonFuelStockRepository.save(oldNonFuelStock);
                return Map.of(EfuelConstants.MESSAGE, "Non-fuel stock has been successfully removed");
            }
            throw new RuntimeException("please provide valid stock type");
        }catch (Exception e){
            log.error("Error on removing stock {} :", e.getMessage());
            throw new RuntimeException(e);
        }
    }

    @Override
    public Map<String, Object> getFuelStockLogByDate(Integer petrolPumpId, String yesterdayDate, String fuelType) {
        try {
            if (petrolPumpId == null || yesterdayDate == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<FuelStockLogResponse> response =fuelStockLogRepository.getAllFuelStockLog(petrolPumpId, yesterdayDate, fuelType);
            if (CollectionUtils.isNotEmpty(response)){
                return Map.of(EfuelConstants.MESSAGE, "All fuel stock log for specific day", EfuelConstants.FUEL_STOCK_LOG, response, EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No fuel stock log data available", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting fuel stock log {} :", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getTankAndFuelStockLogByDate(Integer petrolPumpId, String yesterdayDate, String fuelType) {
        try {
            if (petrolPumpId == null || yesterdayDate == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            LocalDate toDate = LocalDate.parse(yesterdayDate, formatter);
            LocalDate startDate = toDate.minusDays(30);

            List<String> last30Dates = fuelStockLogRepository.findLast30DaysCreatedDates(petrolPumpId, fuelType, startDate.format(formatter), toDate.format(formatter));

            System.err.println("last date:-"+last30Dates.get(0));

            List<TankAndStockResponse> response =fuelStockRepository.getTankAndStockByPumpAndFuelAndDate(petrolPumpId, fuelType, last30Dates.get(0));
            if (CollectionUtils.isNotEmpty(response)){
                return Map.of(EfuelConstants.MESSAGE, "All tank and fuel stock log for specific day", EfuelConstants.FUEL_STOCK_LOG, response, EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No tank and fuel stock log data available", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting tank and fuel stock log {} :", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> meeterReading(Integer petrolPumpId, String fuelType, String date) {
        try {
            if (petrolPumpId == null || fuelType == null || date == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<Object[]> results = nozzleRepository.findNozzleReadingsByPumpIdFuelTypeAndDate(
                    petrolPumpId, fuelType, date
            );

            if (CollectionUtils.isEmpty(results)) {
                return Map.of(EfuelConstants.MESSAGE, "No meter reading available");
            }

            Map<String, List<DispensingResponse.NozzleResponse>> grouped = new LinkedHashMap<>();

            for (Object[] row : results) {
                Integer nozzleId = (Integer) row[1];
                Double openingReading = row[2] != null ? ((Number) row[2]).doubleValue() : null;
                Double closingReading = row[3] != null ? ((Number) row[3]).doubleValue() : null;
                Double saleVolume = row[6] != null ? ((Number) row[6]).doubleValue() : null;
                Integer nozzleNumber = (Integer) row[10];
                String fuel = (String) row[11];
                String unitSerialNo = (String) row[12];

                DispensingResponse.NozzleResponse nozzleDto = DispensingResponse.NozzleResponse.builder()
                        .id(nozzleId)
                        .nozzleNumber(nozzleNumber)
                        .fuelType(fuel)
                        .openingNozzle(openingReading)
                        .closingNozzle(closingReading)
                        .saleVolume(saleVolume)
                        .build();

                grouped.computeIfAbsent(unitSerialNo, k -> new ArrayList<>()).add(nozzleDto);
            }

            List<DispensingResponse> responses = grouped.entrySet().stream()
                    .map(entry -> DispensingResponse.builder()
                            .unitSerialNo(entry.getKey())
                            .nozzles(entry.getValue())
                            .build())
                    .toList();

            return Map.of(
                    EfuelConstants.MESSAGE, "Meter reading for " + date,
                    "meter_reading", responses,
                    EfuelConstants.STATUS, EfuelConstants.SUCCESS
            );

        } catch (Exception e) {
            log.error("Error on getting meter reading: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Transactional
    @Override
    public String saveDailySalesData(List<DailySalesInput> salesInputList) throws Exception {
        if (salesInputList == null || salesInputList.isEmpty()) {
            throw new IllegalArgumentException("At least one DailySalesInput object must be provided.");
        }

        String todayDate = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
        LocalDateTime todayDateTime = LocalDateTime.parse(todayDate, inputFormatter);
        String formattedTodayDate = todayDateTime.toLocalDate().format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));

        for (DailySalesInput salesInput : salesInputList) {
            String fuelType = salesInput.getFuelType();
            Integer userId = salesInput.getUserId();

            User user = userRepository.findById(userId)
                    .orElseThrow(() -> new RuntimeException("User not found with ID: " + userId));
            Integer roleId = user.getRole().getId();

            for (SalesInput saleInput : salesInput.getSales()) {
                boolean saleExists = saleRepository.existsByFuelTypeAndSaleDate(fuelType, salesInput.getDate());

                Sale savedSale;
                if (!saleExists) {
                    Sale sale = new Sale();
                    sale.setPetrolPumpId(salesInput.getPetrolPumpId());
                    DateTimeFormatter requestFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
                    DateTimeFormatter dbFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

                    LocalDate parsedDate = LocalDate.parse(salesInput.getDate(), requestFormatter);
                    String formattedDate = parsedDate.format(dbFormatter);

                    sale.setSaleDate(formattedDate);
                    sale.setApproveStatus(EfuelConstants.STATUS_ACTIVE);
                    sale.setUserId(userId);
                    sale.setFuelType(fuelType);
                    sale.setIsApproved(roleId == 3);

                    if (salesInput.getDailySalesReportImage() != null && !salesInput.getDailySalesReportImage().isEmpty()) {
                        sale.setDailySalesReport(uploadImageHelper.saveBase64Image(salesInput.getDailySalesReportImage()));
                    }

                    savedSale = saleRepository.save(sale);
                } else {
                    savedSale = saleRepository.findByFuelTypeAndSaleDate(fuelType, formattedTodayDate)
                            .orElseThrow(() -> new RuntimeException("Sale not found for fuelType: " + fuelType + " and saleDate: " + formattedTodayDate));
                }

                SalesCalculation salesCalc = new SalesCalculation();
                salesCalc.setTankNumber(saleInput.getTankNumber());
                salesCalc.setTestingQuantity(saleInput.getTestingQuantity().intValue());
                salesCalc.setYesterdaySales(saleInput.getYesterdaySales());
                salesCalc.setTodaysSales(saleInput.getTodaysSales());
                salesCalc.setPetrolPumpId(salesInput.getPetrolPumpId());
                salesCalc.setCumulativeSales(saleInput.getCumulativeSales());
                salesCalc.setSaleId(savedSale.getId());
                salesCalculationRepository.save(salesCalc);

                // Dip
                List<Dip> dips = salesInput.getDipDetails().stream()
                        .filter(d -> d.getTankNumber().equals(saleInput.getTankNumber()))
                        .map(dipInput -> {
                            Dip dip = new Dip();
                            dip.setTankNumber(dipInput.getTankNumber());
                            dip.setDip(dipInput.getDip());
                            dip.setWaterDip(dipInput.getWaterDip());
                            dip.setSaleId(savedSale.getId());
                            dip.setCreatedTime(LocalDateTime.now());
                            dip.setUpdatedTime(LocalDateTime.now());
                            return dip;
                        })
                        .collect(Collectors.toList());
                dipRepository.saveAll(dips);


                List<FuelStockLog> fuelStockLogs = salesInput.getStockDetails().stream()
                        .map(stockInput -> {
                            FuelStock fuelStock = fuelStockRepository.findById(stockInput.getId())
                                    .orElseThrow(() -> new RuntimeException("FuelStock not found with ID: " + stockInput.getId()));

                            // Convert date (dd/MM/yyyy) from Excel into LocalDateTime with current time
                            DateTimeFormatter requestFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
                            LocalDate parsedDate = LocalDate.parse(salesInput.getDate(), requestFormatter);

                            // Combine parsed date with current local time
                            LocalDateTime dateTimeWithNow = parsedDate.atTime(LocalTime.now());

                            // Format it as dd-MM-yyyy HH:mm:ss
                            DateTimeFormatter fullFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss");
                            String formattedDateTime = dateTimeWithNow.format(fullFormatter);

                            FuelStockLog stockLog = new FuelStockLog();
                            stockLog.setFuelStock(fuelStock);
                            stockLog.setTankNumber(saleInput.getTankNumber());
                            stockLog.setFuelStockId(stockInput.getId());
                            stockLog.setOpeningStock(stockInput.getOpeningStock());
                            stockLog.setReceipt(stockInput.getReceipt());
                            stockLog.setCurrentStock(stockInput.getCurrentStock());
                            stockLog.setClosingStock(stockInput.getClosingStock());
                            stockLog.setSaleId(savedSale.getId());
                            stockLog.setCreatedTime(formattedTodayDate);
                            stockLog.setUpdatedTime(formattedTodayDate);
                            stockLog.setDate(formattedDateTime);
                            return stockLog;
                        })
                        .collect(Collectors.toList());
                fuelStockLogRepository.saveAll(fuelStockLogs);
            }
        }

        return EfuelConstants.SALES_FUEL_SUBMIT;
    }



    @Override
    public String uploadLastSixMonthsDailySalesExcel(MultipartFile file) throws Exception {
        List<DailySalesInput> salesInputList = new ArrayList<>();
        DataFormatter formatter = new DataFormatter();

        try (XSSFWorkbook workbook = new XSSFWorkbook(file.getInputStream())) {
            XSSFSheet sheet = workbook.getSheet("DailySalesData");
            if (sheet == null) throw new RuntimeException("Sheet 'DailySalesData' not found");

            for (int i = 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;

                String date = formatter.formatCellValue(row.getCell(0)); // dd/MM/yyyy
                String fuelType = formatter.formatCellValue(row.getCell(1));
                Integer tankNumber = (int) row.getCell(2).getNumericCellValue();
                Integer testingQuantity = (int) row.getCell(3).getNumericCellValue();
                Double yesterdaySales = row.getCell(4).getNumericCellValue();
                Double todaysSales = row.getCell(5).getNumericCellValue();
                Double cumulativeSales = row.getCell(6).getNumericCellValue();
                Double dip = row.getCell(7).getNumericCellValue();
                Double waterDip = row.getCell(8).getNumericCellValue();
                Double openingStock = row.getCell(9).getNumericCellValue();
                Double receipt = row.getCell(10).getNumericCellValue();
                Double closingStock = row.getCell(11).getNumericCellValue();
                Double currentStock = row.getCell(12).getNumericCellValue();
                Integer petrolPumpId = (int) row.getCell(13).getNumericCellValue();
                String email = formatter.formatCellValue(row.getCell(14));

                User user = userRepository.findByEmailId(email)
                        .orElseThrow(() -> new RuntimeException("User not found with email: " + email));
                Integer userId = user.getId();

                // Build SalesInput
                SalesInput salesInput = new SalesInput();
                salesInput.setTankNumber(tankNumber);
                salesInput.setTestingQuantity(testingQuantity);
                salesInput.setYesterdaySales(yesterdaySales);
                salesInput.setTodaysSales(todaysSales);
                salesInput.setCumulativeSales(cumulativeSales);

                // DipInput
                DipInput dipInput = new DipInput(tankNumber, dip, waterDip);

                // StockInput
                FuelStockInput stockInput = new FuelStockInput();
                FuelStock fuelStock = fuelStockRepository.findByFuelTypeAndTankNumberAndPetrolPumpId(fuelType, tankNumber, petrolPumpId)
                        .orElseThrow(() -> new RuntimeException("FuelStock not found for FuelType: " + fuelType + ", TankNumber: " + tankNumber + ", PetrolPumpId: " + petrolPumpId));
                stockInput.setId(fuelStock.getId());
                stockInput.setFuelType(fuelType);
                stockInput.setTankNumber(tankNumber);
                stockInput.setOpeningStock(openingStock);
                stockInput.setReceipt(receipt);
                stockInput.setClosingStock(closingStock);
                stockInput.setCurrentStock(currentStock);
                stockInput.setPetrolPumpId(petrolPumpId);

                // Build main DailySalesInput
                DailySalesInput dailySales = new DailySalesInput();
                dailySales.setDate(date);
                dailySales.setFuelType(fuelType);
                dailySales.setUserId(userId);
                dailySales.setPetrolPumpId(petrolPumpId);
                dailySales.setSales(List.of(salesInput));
                dailySales.setDipDetails(List.of(dipInput));
                dailySales.setStockDetails(List.of(stockInput));

                salesInputList.add(dailySales);
            }
        }

        // Call your existing method
        return saveDailySalesData(salesInputList);
    }


    @Override
    @Transactional
    public String updateDailySalesData(List<DailySalesInput> salesInputList,Integer petrolPumpId) throws Exception {
        for (DailySalesInput salesInput : salesInputList) {
            if (salesInput.getSales() == null || salesInput.getSales().isEmpty()) {
                throw new RuntimeException("Sales data is missing for FuelType: " + salesInput.getFuelType() +
                        ", PumpId: " + petrolPumpId);
            }

            for (SalesInput saleInput : salesInput.getSales()) {
                List<Sale> existingSales = saleRepository.findAllByFuelTypeAndPetrolPumpIdAndSaleDate(
                        salesInput.getFuelType(),
                        petrolPumpId,
                        salesInput.getDate()
                );

                if (existingSales.isEmpty()) {
                    throw new RuntimeException("No existing sales record found for FuelType: " + salesInput.getFuelType() +
                            ", PumpId: " + petrolPumpId);
                }
                for (Sale existingSale : existingSales) {
                    existingSale.setFuelType(salesInput.getFuelType());

                    if (salesInput.getDailySalesReportImage() != null && !salesInput.getDailySalesReportImage().isEmpty()) {


                            existingSale.setDailySalesReport(uploadImageHelper.saveBase64Image(salesInput.getDailySalesReportImage()));

                    }
                    saleRepository.save(existingSale);

                    for (SalesInput sale : salesInput.getSales()) {
                        SalesCalculation calculation = new SalesCalculation();
                        calculation.setCumulativeSales(sale.getCumulativeSales());
                        calculation.setTodaysSales(sale.getTodaysSales());
                        calculation.setYesterdaySales(sale.getYesterdaySales());
                        calculation.setTestingQuantity(sale.getTestingQuantity());
                        calculation.setTankNumber(sale.getTankNumber());

                        salesCalculationRepository.save(calculation);
                    }

                    updateDipDetails(existingSale, salesInput.getDipDetails());
                    updateFuelStockLogs(existingSale, salesInput.getStockDetails());
                    updateNozzleReadings(existingSale, salesInput.getMeterReading());
                }
            }
        }

        return "Sales reports updated successfully";
    }



    private void updateDipDetails(Sale existingSale, List<DipInput> dipDetails) {
        List<Dip> existingDips = dipRepository.findBySaleId(existingSale.getId());
        for (DipInput dipInput : dipDetails) {
            Dip dip = existingDips.stream()
                    .filter(d -> d.getTankNumber().equals(dipInput.getTankNumber()))
                    .findFirst()
                    .orElse(new Dip());
            dip.setTankNumber(dipInput.getTankNumber());
            dip.setDip(dipInput.getDip());
            dip.setWaterDip(dipInput.getWaterDip());
            dip.setUpdatedTime(LocalDateTime.now());
            dip.setCreatedTime(dip.getCreatedTime() == null ? LocalDateTime.now() : dip.getCreatedTime());
            dipRepository.save(dip);
        }
    }

    private void updateFuelStockLogs(Sale existingSale, List<FuelStockInput> stockDetails) {
        List<FuelStockLog> existingLogs = fuelStockLogRepository.findByFuelSaleId(existingSale.getId());
        for (FuelStockInput input : stockDetails) {
            FuelStock fuelStock = fuelStockRepository.findById(input.getId())
                    .orElseThrow(() -> new RuntimeException("FuelStock not found with ID: " + input.getId()));

            FuelStockLog log = existingLogs.stream()
                    .filter(l -> l.getFuelStockId().equals(input.getId()))
                    .findFirst()
                    .orElse(new FuelStockLog());

            log.setFuelStock(fuelStock);
            log.setFuelStockId(input.getId());
            log.setOpeningStock(input.getOpeningStock());
            log.setReceipt(input.getReceipt());
            log.setClosingStock(input.getClosingStock());
            log.setCreatedTime(log.getCreatedTime() == null ? EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString() : log.getCreatedTime());
            log.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());

            fuelStockLogRepository.save(log);
        }
    }

    private void updateNozzleReadings(Sale existingSale, List<NozzleReadingInput> meterReadings) {
        if (meterReadings == null || meterReadings.isEmpty()) {
            return;
        }

        List<NozzleReading> existingReadings = nozzleReadingRepository.findByFuelSaleId(existingSale.getId());

        for (NozzleReadingInput input : meterReadings) {
            if (input.getNozzle1() == null || input.getNozzle1().isEmpty()) continue;

            for (NozzleInput nozzleInput : input.getNozzle1()) {
                Integer nozzleNumber = Integer.parseInt(nozzleInput.getNozzleNo());
                Nozzle nozzle = nozzleRepository.findByNozzleNumber(nozzleNumber);
                if (nozzle == null) throw new RuntimeException("Nozzle not found: " + nozzleNumber);

                NozzleReading reading = existingReadings.stream()
                        .filter(r -> r.getNozzleId().equals(nozzle.getId()))
                        .findFirst()
                        .orElse(new NozzleReading());

                reading.setNozzleId(nozzle.getId());
                reading.setOpeningReading(input.getOpeningNozzleReading());
                reading.setClosingReading(nozzleInput.getClosingReading());
                reading.setSaleAmount(input.getSaleAmount());
                reading.setFuelSaleId(existingSale.getId());
                reading.setCreatedTime(reading.getCreatedTime() == null ? LocalDateTime.now() : reading.getCreatedTime());
                reading.setUpdatedTime(LocalDateTime.now());

                nozzleReadingRepository.save(reading);
            }
        }
    }


    @Override
    public ResponseEntity<?> getDailySalesRegiterDeails(String saleDate, Integer petrolPumpId) {
        List<Sale> sale = saleRepository.findBySaleDateAndPetrolPumpId(saleDate, petrolPumpId);

        if (sale == null || sale.isEmpty()) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body("No sale data found");
        }

        List<DailyReportResponse> dailyReportResponse = new ArrayList<>();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        for (Sale sale1 : sale) {
            DailyReportResponse response = new DailyReportResponse();
            response.setId(sale1.getId());
            response.setSaleDate(sale1.getSaleDate().formatted(formatter));

            if (sale1.getUser() != null && sale1.getUser().getId() != 0) {
                response.setCreatedBy(sale1.getUser().getFullName());
            } else {
                response.setCreatedBy("Unknown User");
            }

            try {
                String filePath = uploadPath + File.separator + sale1.getDailySalesReport();
                Path path = Paths.get(filePath);
                byte[] imageBytes = Files.readAllBytes(path);
                String base64Image = Base64.getEncoder().encodeToString(imageBytes);
                response.setDailySalesReport(base64Image);
            } catch (Exception e) {
                e.printStackTrace();
                response.setDailySalesReport(null);
            }

            List<FuelTypeResponse> fuelTypes = new ArrayList<>();
            FuelTypeResponse fuelType = new FuelTypeResponse();
            fuelType.setGroup(sale1.getFuelType());

            List<Dip> dips = dipRepository.findBySaleId(sale1.getId());
            List<DipData> dipDataList = dips.stream()
                    .map(d -> new DipData(d.getTankNumber(),d.getId(), d.getDip(), d.getWaterDip()))
                    .collect(Collectors.toList());
            fuelType.setDipLists(dipDataList);

            List<FuelStockLog> stocks = fuelStockLogRepository.findByFuelSaleId(sale1.getId());

            List<StockData> stockDataList = stocks.stream().map(s -> {
                return new StockData(
                        s.getTankNumber(),
                        s.getOpeningStock(),
                        s.getReceipt(),
                        s.getClosingStock()
                );
            }).collect(Collectors.toList());


            fuelType.setStockList(stockDataList);

            List<NozzleReading> readings = nozzleReadingRepository.findNozzleReadingByDate(saleDate, petrolPumpId);
            List<NozzleReading> filteredReadings = readings.stream()
                    .filter(n -> n.getFuelSaleId().equals(sale1.getId()))
                    .toList();
            Map<String, List<NozzleReading>> groupedByUnit = filteredReadings.stream()
                    .collect(Collectors.groupingBy(
                            r -> r.getNozzle().getDispensingUnit().getUnitSerialNo()
                    ));
            List<MeterData> meterList = groupedByUnit.entrySet().stream()
                    .map(entry -> new MeterData(entry.getKey(), entry.getValue()))
                    .collect(Collectors.toList());
            fuelType.setMeterList(meterList);
            List<SalesCalculation> saleDetails = salesCalculationRepository.findAllBySaleId(sale1.getId());
            List<SalesData> salesList = saleDetails.stream()
                    .map(s -> new SalesData(
                            s.getTankNumber(),
                            s.getTestingQuantity(),
                            s.getTodaysSales(),
                            s.getCumulativeSales(),
                            s.getYesterdaySales()
                    ))
                    .collect(Collectors.toList());
            fuelType.setSalesList(salesList);

            fuelTypes.add(fuelType);
            response.setFuelTypes(fuelTypes);

            dailyReportResponse.add(response);
        }

        return ResponseEntity.ok(dailyReportResponse);
    }

    @Override
    public List<Sale> getSalesBetweenDates(LocalDate startDate, LocalDate endDate, Integer petrolPumpId) {
        LocalDateTime startDateTime = startDate.atStartOfDay();
        LocalDateTime endDateTime = endDate.atTime(23, 59, 59);
        return saleRepository.getRecordsByCreatedTimeAndPumpId(startDateTime, endDateTime, petrolPumpId);
    }

    @Override
    public byte[] generateDSRExcel(List<Sale> sales, Integer petrolPumpId) throws IOException {
        Workbook workbook = new XSSFWorkbook();
        Sheet sheet = workbook.createSheet("DSR");

        Row headerRow1 = sheet.createRow(0);
        Row headerRow2 = sheet.createRow(1);

        // ✅ Fetch dynamic tank & pump numbers
        List<Integer> tankNumbers = tankRepository.findTankNumbersByPumpId(petrolPumpId);
        List<Integer> pumpNumbers = petrolPumpRepository.findPumpNumbersByPetrolPumpId(petrolPumpId);

        int colIndex = 0;
        sheet.addMergedRegion(new CellRangeAddress(0, 1, colIndex, colIndex));
        headerRow1.createCell(colIndex).setCellValue("Date");
        colIndex++;

        // ✅ Tank Headers
        for (Integer tank : tankNumbers) {
            int startCol = colIndex;
            headerRow2.createCell(colIndex++).setCellValue("Dip");
            headerRow2.createCell(colIndex++).setCellValue("Water Dip");
            sheet.addMergedRegion(new CellRangeAddress(0, 0, startCol, colIndex - 1));
            headerRow1.createCell(startCol).setCellValue("Tank " + tank);
        }

        // ✅ Stock Columns
        sheet.addMergedRegion(new CellRangeAddress(0, 1, colIndex, colIndex));
        headerRow1.createCell(colIndex).setCellValue("Opening Stock");
        colIndex++;

        sheet.addMergedRegion(new CellRangeAddress(0, 1, colIndex, colIndex));
        headerRow1.createCell(colIndex).setCellValue("Receipt");
        colIndex++;

        // ✅ Pump Headers
        int pumpStart = colIndex;
        for (Integer pump : pumpNumbers) {
            headerRow2.createCell(colIndex++).setCellValue("Pump " + pump + " Opening");
            headerRow2.createCell(colIndex++).setCellValue("Pump " + pump + " Sale");
        }
        sheet.addMergedRegion(new CellRangeAddress(0, 0, pumpStart, colIndex - 1));
        headerRow1.createCell(pumpStart).setCellValue("Pumps");

        int rowIndex = 2;

        for (Sale sale : sales) {
            Row row = sheet.createRow(rowIndex++);
            int col = 0;

            LocalDate saleDate = LocalDate.parse(sale.getSaleDate(), DateTimeFormatter.ofPattern("dd-MM-yyyy"));
            row.createCell(col++).setCellValue(saleDate.toString());

            // ✅ Fetch Dip readings for tanks
            Map<Integer, Dip> dipMap = dipRepository.findByDateAndPumpId(sale.getSaleDate(), petrolPumpId)
                    .stream()
                    .collect(Collectors.toMap(Dip::getTankNumber, d -> d));

            for (Integer tank : tankNumbers) {
                Dip dip = dipMap.get(tank);
                row.createCell(col++).setCellValue(dip != null ? dip.getDip() : 0.0);
                row.createCell(col++).setCellValue(dip != null ? dip.getWaterDip() : 0.0);
            }

            // ✅ Fetch Stock info from FuelStockLog
            FuelStockLog stockLog = fuelStockLogRepository.findByDateAndPumpId(sale.getSaleDate(), petrolPumpId);
            row.createCell(col++).setCellValue(stockLog != null ? stockLog.getOpeningStock() : 0.0);
            row.createCell(col++).setCellValue(stockLog != null ? stockLog.getReceipt() : 0.0);

            // Convert saleDate to String in "dd-MM-yyyy" format if needed
            String saleDateStr = saleDate.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));

            Map<Integer, NozzleReading> nozzleMap = nozzleReadingRepository
                    .findByDateAndPumpId(saleDateStr, petrolPumpId)
                    .stream()
                    .collect(Collectors.toMap(
                            nr -> nr.getNozzle().getDispensingUnit().getPetrolPumpId(),
                            nr -> nr
                    ));


            for (Integer pump : pumpNumbers) {
                NozzleReading nr = nozzleMap.get(pump);
                row.createCell(col++).setCellValue(nr != null ? nr.getOpeningReading() : 0);
                row.createCell(col++).setCellValue(nr != null ? nr.getSaleVolume() : 0);
            }
        }

        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        workbook.write(bos);
        workbook.close();
        return bos.toByteArray();
    }



    @Override
    public byte[] generateSalesCalculationExcel(List<LocalDate> dates, Integer petrolPumpId) throws IOException {

        if (dates == null || dates.isEmpty() || petrolPumpId == null) {
            return null; // No data, skip Excel generation
        }

        // ===== Fetch all data =====
        Map<LocalDate, Double> openingMap = saleCalculationRepository.findOpeningBalanceForDates(petrolPumpId, dates)
                .stream().collect(Collectors.toMap(
                        row -> ((java.sql.Date) row[0]).toLocalDate(),
                        row -> ((Number) row[1]).doubleValue()
                ));

        Map<LocalDate, Double> closingMap = saleCalculationRepository.findClosingBalanceForDates(petrolPumpId, dates)
                .stream().collect(Collectors.toMap(
                        row -> ((java.sql.Date) row[0]).toLocalDate(),
                        row -> ((Number) row[1]).doubleValue()
                ));

        Map<LocalDate, Double> expensesMap = expenseRepository.findExpensesForDates(petrolPumpId, dates)
                .stream().collect(Collectors.toMap(
                        row -> ((java.sql.Date) row[0]).toLocalDate(),
                        row -> ((Number) row[1]).doubleValue()
                ));

        Map<LocalDate, Double> creditPaymentsMap = paymentRepository.findCreditPaymentsForDates(petrolPumpId, dates)
                .stream().collect(Collectors.toMap(
                        row -> ((java.sql.Date) row[0]).toLocalDate(),
                        row -> ((Number) row[1]).doubleValue()
                ));

        List<Object[]> rawFuelSales = nozzleReadingRepository.findFuelSalesForMultipleDates(petrolPumpId, dates);
        if (openingMap.isEmpty() && closingMap.isEmpty() && expensesMap.isEmpty() &&
                creditPaymentsMap.isEmpty() && rawFuelSales.isEmpty()) {
            return null; // No data at all, skip Excel
        }

        Map<LocalDate, Map<String, Double>> fuelSalesMap = new HashMap<>();
        for (Object[] row : rawFuelSales) {
            LocalDate date = ((java.sql.Date) row[0]).toLocalDate();
            String fuelType = row[1].toString();
            Double amount = ((Number) row[2]).doubleValue();
            fuelSalesMap.computeIfAbsent(date, d -> new HashMap<>()).merge(fuelType, amount, Double::sum);
        }

        Map<String, Double> fuelPriceMap = fuelDetailsTableRepository.findLatestFuelPrices(petrolPumpId)
                .stream().collect(Collectors.toMap(
                        row -> (String) row[0],
                        row -> (Double) row[1]
                ));

        Map<LocalDate, List<NonFuelSale>> nonFuelMap = nonFuelSaleRepository.findNonFuelSalesByPumpAndDates(petrolPumpId, dates)
                .stream().collect(Collectors.groupingBy(n -> LocalDate.parse(n.getSoldDate().split(" ")[0], DateTimeFormatter.ofPattern("dd-MM-yyyy"))));

        // ===== Check if there is any meaningful data =====
        boolean hasData = dates.stream().anyMatch(date ->
                openingMap.getOrDefault(date, 0.0) > 0 ||
                        closingMap.getOrDefault(date, 0.0) > 0 ||
                        expensesMap.getOrDefault(date, 0.0) > 0 ||
                        creditPaymentsMap.getOrDefault(date, 0.0) > 0 ||
                        !fuelSalesMap.getOrDefault(date, Map.of()).isEmpty() ||
                        !nonFuelMap.getOrDefault(date, List.of()).isEmpty()
        );

        if (!hasData) {
            return null; // Skip Excel if all data is empty
        }

        // ===== Generate Excel =====
        Workbook workbook = new XSSFWorkbook();
        Sheet sheet = workbook.createSheet("Sales Calculation");

        Row headerRow = sheet.createRow(0);
        String[] headers = {"Date", "Opening Balance", "Petrol Qty", "Petrol Amount",
                "Diesel Qty", "Diesel Amount", "Expense", "Credit Payment",
                "Non-Fuel: Product Category", "UOM Qty", "Payment Type", "Non-Fuel Total",
                "Closing Balance"};
        for (int i = 0; i < headers.length; i++) headerRow.createCell(i).setCellValue(headers[i]);

        int rowIndex = 1;
        for (LocalDate date : dates) {
            boolean rowHasData = openingMap.getOrDefault(date, 0.0) > 0 ||
                    closingMap.getOrDefault(date, 0.0) > 0 ||
                    expensesMap.getOrDefault(date, 0.0) > 0 ||
                    creditPaymentsMap.getOrDefault(date, 0.0) > 0 ||
                    !fuelSalesMap.getOrDefault(date, Map.of()).isEmpty() ||
                    !nonFuelMap.getOrDefault(date, List.of()).isEmpty();

            if (!rowHasData) continue; // Skip empty rows

            Row row = sheet.createRow(rowIndex++);
            int col = 0;

            row.createCell(col++).setCellValue(date.format(DateTimeFormatter.ofPattern("dd-MM-yyyy")));
            row.createCell(col++).setCellValue(openingMap.getOrDefault(date, 0.0));

            Double petrolAmount = fuelSalesMap.getOrDefault(date, Map.of()).getOrDefault("Petrol", 0.0);
            Double petrolPrice = fuelPriceMap.getOrDefault("Petrol", 1.0);
            row.createCell(col++).setCellValue(petrolPrice > 0 ? petrolAmount / petrolPrice : 0.0);
            row.createCell(col++).setCellValue(petrolAmount);

            Double dieselAmount = fuelSalesMap.getOrDefault(date, Map.of()).getOrDefault("Diesel", 0.0);
            Double dieselPrice = fuelPriceMap.getOrDefault("Diesel", 1.0);
            row.createCell(col++).setCellValue(dieselPrice > 0 ? dieselAmount / dieselPrice : 0.0);
            row.createCell(col++).setCellValue(dieselAmount);

            row.createCell(col++).setCellValue(expensesMap.getOrDefault(date, 0.0));
            row.createCell(col++).setCellValue(creditPaymentsMap.getOrDefault(date, 0.0));

            List<NonFuelSale> nonFuelList = nonFuelMap.getOrDefault(date, List.of());
            if (!nonFuelList.isEmpty()) {
                NonFuelSale nfs = nonFuelList.get(0);
                row.createCell(col++).setCellValue(nfs.getProductCategory());
                row.createCell(col++).setCellValue(nfs.getUomQty());
                row.createCell(col++).setCellValue(nfs.getPaymentType());
                row.createCell(col++).setCellValue(nfs.getTotal());
            } else {
                col += 4;
            }

            row.createCell(col).setCellValue(closingMap.getOrDefault(date, 0.0));
        }

        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        workbook.write(bos);
        workbook.close();
        return bos.toByteArray();
    }


//    public byte[] generateExcel(List<Sale> sales) throws IOException {
//        Workbook workbook = new XSSFWorkbook();
//        Sheet sheet = workbook.createSheet("Daily Sale Register");
//
//        Row headerRow1 = sheet.createRow(0);
//        Row headerRow2 = sheet.createRow(1);
//
//        List<Integer> tankNumbers = List.of(1, 2);
//        List<Integer> pumpNumbers = List.of(1, 2, 3);
//
//        int colIndex = 0;
//        sheet.addMergedRegion(new CellRangeAddress(0, 1, colIndex, colIndex));
//        headerRow1.createCell(colIndex).setCellValue("Date");
//        colIndex++;
//
//        for (Integer tank : tankNumbers) {
//            int startCol = colIndex;
//            headerRow2.createCell(colIndex++).setCellValue("Dip");
//            headerRow2.createCell(colIndex++).setCellValue("Water Dip");
//            sheet.addMergedRegion(new CellRangeAddress(0, 0, startCol, colIndex - 1));
//            headerRow1.createCell(startCol).setCellValue("Tank " + tank);
//        }
//
//        sheet.addMergedRegion(new CellRangeAddress(0, 1, colIndex, colIndex));
//        headerRow1.createCell(colIndex).setCellValue("Opening Stock");
//        colIndex++;
//
//        sheet.addMergedRegion(new CellRangeAddress(0, 1, colIndex, colIndex));
//        headerRow1.createCell(colIndex).setCellValue("Receipt");
//        colIndex++;
//
//        int pumpStart = colIndex;
//        for (Integer pump : pumpNumbers) {
//            headerRow2.createCell(colIndex++).setCellValue("Pump " + pump + " Opening");
//            headerRow2.createCell(colIndex++).setCellValue("Pump " + pump + " Sale");
//        }
//        sheet.addMergedRegion(new CellRangeAddress(0, 0, pumpStart, colIndex - 1));
//        headerRow1.createCell(pumpStart).setCellValue("Pumps");
//
//        int rowIndex = 2;
//        for (Sale sale : sales) {
//            Row dataRow = sheet.createRow(rowIndex++);
//            int dataCol = 0;
//            dataRow.createCell(dataCol++).setCellValue(sale.getSaleDate().toString());
//
//            for (Integer tank : tankNumbers) {
//                dataRow.createCell(dataCol++).setCellValue(100.0);
//                dataRow.createCell(dataCol++).setCellValue(5.0);
//            }
//
//            dataRow.createCell(dataCol++).setCellValue(500.0);
//            dataRow.createCell(dataCol++).setCellValue(100.0);
//
//            for (Integer pump : pumpNumbers) {
//                dataRow.createCell(dataCol++).setCellValue(12345);
//                dataRow.createCell(dataCol++).setCellValue(10);
//            }
//        }
//
//        ByteArrayOutputStream bos = new ByteArrayOutputStream();
//        workbook.write(bos);
//        workbook.close();
//
//        return bos.toByteArray();
//    }


//    @Override
//    public Map<String, Object> getMonthlyGroupedFuelStockLogs(Integer petrolPumpId) {
//        List<FuelStockLog> logs = fuelStockLogRepository.findByPetrolPumpId(petrolPumpId);
//        System.err.println("Total logs fetched: " + logs.size());
//
//        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
//        DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("MMMM-yyyy");
//        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//
//        List<Map<String, Object>> finalList = logs.stream()
//                .filter(log -> log.getFuelStock() != null && log.getFuelStock().getFuelType() != null)
//                .collect(Collectors.groupingBy(log -> {
//                    LocalDateTime date = LocalDateTime.parse(log.getCreatedTime(), inputFormatter);
//                    return date.format(monthFormatter);
//                }, LinkedHashMap::new, Collectors.collectingAndThen(Collectors.toList(), logsInMonth -> {
//
//                    Map<String, List<FuelStockLog>> dateGroup = logsInMonth.stream()
//                            .collect(Collectors.groupingBy(log -> {
//                                LocalDateTime date = LocalDateTime.parse(log.getDate(), inputFormatter);
//                                return date.format(dateFormatter);
//                            }, LinkedHashMap::new, Collectors.toList()));
//
//                    List<Map<String, Object>> dateWiseList = dateGroup.entrySet().stream().map(entry -> {
//                        String date = entry.getKey();
//                        List<FuelStockLog> logsOnDate = entry.getValue();
//
//                        Map<String, Object> dateEntry = new LinkedHashMap<>();
//                        dateEntry.put("date", date);
//
//                        Map<String, List<TankStockResponse>> fuelTypeMap = logsOnDate.stream()
//                                .collect(Collectors.groupingBy(log -> log.getFuelStock().getFuelType(),
//                                        Collectors.mapping(log -> {
//
//                                            // ✅ Parse current date
//                                            LocalDateTime logDateTime = LocalDateTime.parse(log.getDate(), inputFormatter);
//                                            LocalDate yesterday = logDateTime.toLocalDate().minusDays(1);
//
//                                            // ✅ Find yesterday’s closing stock
//                                            FuelStockLog yesterdayLog = fuelStockLogRepository.findYesterdayClosingStock(
//                                                    petrolPumpId,
//                                                    log.getTankNumber(),
//                                                    yesterday.format(DateTimeFormatter.ofPattern("dd-MM-yyyy")) + "%"
//                                            );
//
//                                            double yesterdayClosing = (yesterdayLog != null && yesterdayLog.getCurrentStock() != null)
//                                                    ? yesterdayLog.getCurrentStock() : 0.0;
//
//                                            // ✅ Fetch nozzle readings for same pump, date, tank & fuel type
//                                            List<NozzleReading> nozzleReadings = nozzleReadingRepository
//                                                    .fetchByPetrolPumpIdAndDate(
//                                                            petrolPumpId,
//                                                            logDateTime.toLocalDate().format(DateTimeFormatter.ofPattern("dd-MM-yyyy"))
//                                                    );
//
//                                            double totalSaleVolume = nozzleReadings.stream()
//                                                    .filter(nr -> nr.getNozzle() != null
//                                                            && nr.getNozzle().getFuelType() != null
//                                                            && nr.getNozzle().getFuelType().equals(log.getFuelStock().getFuelType())
//                                                            && nr.getNozzle().getTankNumber().equals(log.getTankNumber())
//                                                    )
//                                                    .mapToDouble(nr -> nr.getSaleVolume() != null ? nr.getSaleVolume() : 0.0)
//                                                    .sum();
//
//                                            // ✅ Stock calculations
//                                            double totalStock = yesterdayClosing + (log.getReceipt() != null ? log.getReceipt() : 0.0);
//                                            double expectedClosing = totalStock - totalSaleVolume;
//                                            double actualClosing = (log.getCurrentStock() != null ? log.getCurrentStock() : 0.0);
//                                            double variation = expectedClosing - actualClosing;
//
//                                            return TankStockResponse.builder()
//                                                    .tank(log.getTankNumber())
//                                                    .variation(variation)
//                                                    .build();
//                                        }, Collectors.toList())));
//
//                        List<Map<String, Object>> fuelDetailsList = fuelTypeMap.entrySet().stream()
//                                .map(fuelEntry -> {
//                                    Map<String, Object> fuelDetail = new LinkedHashMap<>();
//                                    fuelDetail.put("fuelType", fuelEntry.getKey());
//                                    fuelDetail.put("tanks", fuelEntry.getValue());
//                                    return fuelDetail;
//                                }).collect(Collectors.toList());
//
//                        dateEntry.put("fuelDetails", fuelDetailsList);
//
//                        return dateEntry;
//                    }).collect(Collectors.toList());
//
//                    Map<String, Object> monthBlock = new LinkedHashMap<>();
//                    monthBlock.put("monthYear", logsInMonth.isEmpty() ? "" :
//                            LocalDateTime.parse(logsInMonth.get(0).getCreatedTime(), inputFormatter).format(monthFormatter));
//                    monthBlock.put("stockLeveldata", dateWiseList);
//                    return monthBlock;
//                })))
//                .values()
//                .stream()
//                .toList();
//
//        return Map.of(
//                "status", "success",
//                "message", "Monthly grouped fuel stock logs with variation.",
//                "data", finalList
//        );
//    }
//

    private LocalDate extractDate(String rawDate) {
        if (rawDate.length() > 10) {
            return LocalDateTime.parse(rawDate,
                            DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"))
                    .toLocalDate();
        } else {
            return LocalDate.parse(rawDate,
                    DateTimeFormatter.ofPattern("dd-MM-yyyy"));
        }
    }

    @Override
    public Map<String, Object> getMonthlyGroupedFuelStockLogs(Integer petrolPumpId) {

        List<FuelStockLog> logs =
                fuelStockLogRepository.findByPetrolPumpId(petrolPumpId);

        DateTimeFormatter inputFormatter =
                DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
        DateTimeFormatter monthFormatter =
                DateTimeFormatter.ofPattern("MMMM-yyyy");
        DateTimeFormatter dateFormatter =
                DateTimeFormatter.ofPattern("dd/MM/yyyy");
        DateTimeFormatter dbDateFormatter =
                DateTimeFormatter.ofPattern("dd-MM-yyyy");

        // =========================
        // 1. Collect all dates
        // =========================
        Set<String> allDates = logs.stream()
                .map(FuelStockLog::getDate)
                .collect(Collectors.toSet());

        // =========================
        // 2. Bulk fetch
        // =========================
        List<NozzleReading> allNozzles =
                nozzleReadingRepository
                        .fetchByPetrolPumpIdAndDates(petrolPumpId, allDates);

        List<FuelStockLog> yesterdayLogs =
                fuelStockLogRepository
                        .fetchYesterdayClosingStocksBulk(petrolPumpId, allDates);

        // =========================
        // 3. Index in memory
        // =========================
        Map<String, List<NozzleReading>> nozzleMap =
                allNozzles.stream()
                        .collect(Collectors.groupingBy(NozzleReading::getDate));

        Map<String, FuelStockLog> yesterdayMap =
                yesterdayLogs.stream()
                        .collect(Collectors.toMap(
                                l -> l.getTankNumber() + "_" + extractDate(l.getCreatedTime()).format(dbDateFormatter),
                                l -> l,
                                (a, b) -> a
                        ));

        // =========================
        // 4. Build response
        // =========================
        List<Map<String, Object>> finalList =
                logs.stream()
                        .filter(l -> l.getFuelStock() != null)
                        .collect(Collectors.groupingBy(log -> {
                            LocalDateTime dt =
                                    LocalDateTime.parse(log.getCreatedTime(), inputFormatter);
                            return dt.format(monthFormatter);
                        }, LinkedHashMap::new, Collectors.toList()))
                        .entrySet()
                        .stream()
                        .map(monthEntry -> {

                            List<Map<String, Object>> dateWise =
                                    monthEntry.getValue()
                                            .stream()
                                            .collect(Collectors.groupingBy(FuelStockLog::getDate,
                                                    LinkedHashMap::new,
                                                    Collectors.toList()))
                                            .entrySet()
                                            .stream()
                                            .map(dateEntry -> {

                                                String rawDate = dateEntry.getKey();
                                                LocalDate cleanDate = extractDate(rawDate);
                                                List<FuelStockLog> dayLogs = dateEntry.getValue();

                                                Map<String, List<TankStockResponse>> fuelMap =
                                                        dayLogs.stream()
                                                                .collect(Collectors.groupingBy(
                                                                        l -> l.getFuelStock().getFuelType(),
                                                                        Collectors.mapping(l -> {

                                                                            LocalDate logDate =
                                                                                    extractDate(l.getDate());

                                                                            String yesterday =
                                                                                    logDate.minusDays(1)
                                                                                            .format(dbDateFormatter);

                                                                            FuelStockLog yLog =
                                                                                    yesterdayMap.get(
                                                                                            l.getTankNumber() + "_" + yesterday
                                                                                    );

                                                                            double yesterdayClosing =
                                                                                    yLog != null ?
                                                                                            yLog.getCurrentStock() : 0;

                                                                            List<NozzleReading> nrList =
                                                                                    nozzleMap.getOrDefault(rawDate, List.of());

                                                                            double totalSale =
                                                                                    nrList.stream()
                                                                                            .filter(nr ->
                                                                                                    nr.getNozzle().getFuelType()
                                                                                                            .equals(l.getFuelStock().getFuelType())
                                                                                                            && nr.getNozzle().getTankNumber()
                                                                                                            .equals(l.getTankNumber())
                                                                                            )
                                                                                            .mapToDouble(nr ->
                                                                                                    nr.getSaleVolume() != null ?
                                                                                                            nr.getSaleVolume() : 0
                                                                                            )
                                                                                            .sum();

                                                                            double totalStock =
                                                                                    yesterdayClosing +
                                                                                            (l.getReceipt() != null ? l.getReceipt() : 0);

                                                                            double expected =
                                                                                    totalStock - totalSale;

                                                                            double actual =
                                                                                    l.getCurrentStock() != null ?
                                                                                            l.getCurrentStock() : 0;

                                                                            return TankStockResponse.builder()
                                                                                    .tank(l.getTankNumber())
                                                                                    .variation(expected - actual)
                                                                                    .build();

                                                                        }, Collectors.toList())
                                                                ));

                                                List<Map<String, Object>> fuelDetails =
                                                        fuelMap.entrySet()
                                                                .stream()
                                                                .map(f -> Map.of(
                                                                        "fuelType", f.getKey(),
                                                                        "tanks", f.getValue()
                                                                ))
                                                                .toList();

                                                return Map.of(
                                                        "date", cleanDate.format(dateFormatter),
                                                        "fuelDetails", fuelDetails
                                                );
                                            })
                                            .toList();
                            return Map.of(
                                    "monthYear", monthEntry.getKey(),
                                    "stockLeveldata", dateWise
                            );
                        })
                        .toList();

        return Map.of(
                "status", "success",
                "message", "Monthly grouped fuel stock logs with variation",
                "data", finalList
        );
    }



    @Override
    public Map<String, Object> getGroupedFuelStockLogResponse(Integer petrolPumpId, String date) {

        List<NozzleReading> nozzleReadings = nozzleReadingRepository.fetchByPetrolPumpIdAndDate(petrolPumpId, date);
        if (nozzleReadings == null || nozzleReadings.isEmpty()) {
            return Map.of(EfuelConstants.MESSAGE, "No nozzle reading data found for the given date and petrol pump.", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        }

        List<FuelStockLog> logs = fuelStockLogRepository.findByPetrolPumpIdAndCreatedTimeLike(petrolPumpId, date + "%");

        Map<String, List<FuelStockLog>> groupedByFuelType = logs.stream()
                .filter(log -> log.getFuelStock() != null && log.getFuelStock().getFuelType() != null)
                .collect(Collectors.groupingBy(log -> log.getFuelStock().getFuelType()));

        List<FuelStockLogGrResponse> result = new ArrayList<>();

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        LocalDate inputDate = LocalDate.parse(date, formatter);
        String yesterday = inputDate.minusDays(1).format(formatter);
        for (Map.Entry<String, List<FuelStockLog>> entry : groupedByFuelType.entrySet()) {
            String fuelType = entry.getKey();
            List<FuelStockLog> fuelLogs = entry.getValue();

            System.err.println("Processing Fuel Type: " + fuelType + " with " + fuelLogs.size() + " logs.");

            List<FuelOpeningDetailResponse> openingDetails = new ArrayList<>();
            List<ClosingAndVariationResponse> closingDetails = new ArrayList<>();

            for (FuelStockLog log : fuelLogs) {

                // Filter nozzle readings by same fuelType
                List<NozzleReading> relevantNozzles = nozzleReadings.stream()
                        .filter(nr -> nr.getNozzle() != null
                                && nr.getNozzle().getFuelType() != null
                                && nr.getNozzle().getFuelType().equals(fuelType)
                                && nr.getNozzle().getTankNumber().equals(log.getTankNumber())
                                )
                        .toList();


                double totalSaleVolume = relevantNozzles.stream()
                        .mapToDouble(nr -> nr.getSaleVolume() != null ? nr.getSaleVolume() : 0.0)
                        .sum();


                System.err.println("Total Sale Volume: for FuelType: " +fuelType+ " " + totalSaleVolume);
                // 🔹 Step 1: Get yesterday’s closing stock
                System.err.println(yesterday);
                System.err.println("Tank No: " + log.getTankNumber());
                FuelStockLog yesterdayLog = fuelStockLogRepository
                        .findYesterdayClosingStock(
                                petrolPumpId, log.getTankNumber(), yesterday + "%");

                System.err.println("Yesterday Log: " + (yesterdayLog != null ? yesterdayLog.getCurrentStock() : "No data"));

                double openingStock = (yesterdayLog != null && yesterdayLog.getCurrentStock() != null)
                        ? yesterdayLog.getCurrentStock() : 0.0;

                System.err.println(openingStock);

                // 🔹 Step 2: Add receipts
                double totalStock = openingStock + (log.getReceipt() != null ? log.getReceipt() : 0.0);

                openingDetails.add(new FuelOpeningDetailResponse(
                        log.getTankNumber(),
                        openingStock,
                        log.getReceipt(),
                        totalStock
                ));

                // 🔹 Step 3: Apply sales & variance formula
                double expectedClosing = totalStock - totalSaleVolume;
                System.err.println("Expected Closing: " + expectedClosing);
                double actualClosing = (log.getCurrentStock() != null ? log.getCurrentStock() : 0.0);
                System.err.println("Actual Closing: " + actualClosing);
                double variation = expectedClosing - actualClosing;

                closingDetails.add(new ClosingAndVariationResponse(
                        log.getTankNumber(),
                        actualClosing,
                        variation
                ));
            }


            result.add(new FuelStockLogGrResponse(fuelType, openingDetails, closingDetails));
        }


        return Map.of("data", result);
    }

    @Override
    public ByteArrayInputStream generateFuelStockLogExcel(Integer petrolPumpId, String fromDate, String toDate) throws IOException {
        try {
            // Fetch fuel stock logs
            List<FuelStockLog> fuelStockLogs =
                    fuelStockLogRepository.findByPetrolPumpIdAndCreatedTimeBetween(petrolPumpId, fromDate, toDate);

            if (CollectionUtils.isEmpty(fuelStockLogs)) {
                throw new RuntimeException(EfuelConstants.NO_FUEL_STOCK_LOG_DATA_FOUND_FOR_THE_GIVEN_DATE_AND_PETROL_PUMP);
            }

            //  Fetch nozzle readings for same date range
            List<NozzleReading> nozzleReadings =
                    nozzleReadingRepository.fetchByPetrolPumpIdAndDateRange(petrolPumpId, fromDate, toDate);

            Workbook workbook = new XSSFWorkbook();
            ByteArrayOutputStream out = new ByteArrayOutputStream();

            // ✅ Create sheet
            Sheet sheet = workbook.createSheet("Fuel Stock Logs");

            int rowIdx = 0;

            // ✅ Create header style
            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);
            headerStyle.setAlignment(HorizontalAlignment.CENTER);

            // ✅ Header Row
            Row headerRow = sheet.createRow(rowIdx++);
            headerRow.createCell(0).setCellValue("Date");
            headerRow.createCell(1).setCellValue("Fuel Type");
            headerRow.createCell(2).setCellValue("Tank No");
            headerRow.createCell(3).setCellValue("Opening Volume");
            headerRow.createCell(4).setCellValue("Receipt");
            headerRow.createCell(5).setCellValue("Total Stock");
            headerRow.createCell(6).setCellValue("Sale Volume");
            headerRow.createCell(7).setCellValue("Variation");

            for (int i = 0; i <= 7; i++) {
                headerRow.getCell(i).setCellStyle(headerStyle);
            }

            // ✅ Populate rows
            for (FuelStockLog log : fuelStockLogs) {
                Row row = sheet.createRow(rowIdx++);

                String fuelType = log.getFuelStock() != null ? log.getFuelStock().getFuelType() : "N/A";
                Integer tankNo = log.getTankNumber() != null ? log.getTankNumber() : 0;

                double openingStock = log.getOpeningStock() != null ? log.getOpeningStock() : 0.0;
                double receipt = log.getReceipt() != null ? log.getReceipt() : 0.0;
                double closingStock = log.getClosingStock() != null ? log.getClosingStock() : 0.0;

                // ✅ Total Stock = Opening + Receipt
                double totalStock = openingStock + receipt;

                // ✅ Get saleVolume for this fuel type
                double totalSaleVolume = nozzleReadings.stream()
                        .filter(nr -> nr.getNozzle() != null
                                && nr.getNozzle().getFuelType() != null
                                && nr.getNozzle().getFuelType().equals(fuelType))
                        .mapToDouble(nr -> nr.getSaleVolume() != null ? nr.getSaleVolume() : 0.0)
                        .sum();

                // ✅ Variation = Total Stock - Sale Volume
                double variation = totalStock - totalSaleVolume;

                row.createCell(0).setCellValue(log.getCreatedTime() != null ? log.getCreatedTime().toString() : "N/A");
                row.createCell(1).setCellValue(fuelType);
                row.createCell(2).setCellValue(tankNo);
                row.createCell(3).setCellValue(openingStock);
                row.createCell(4).setCellValue(receipt);
                row.createCell(5).setCellValue(totalStock);
                row.createCell(6).setCellValue(totalSaleVolume);
                row.createCell(7).setCellValue(variation);
            }

            // ✅ Auto-size columns
            for (int i = 0; i <= 7; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(out);
            return new ByteArrayInputStream(out.toByteArray());

        } catch (RuntimeException e) {
            throw e;
        }
    }

    private Double calculateVariation(FuelStockLog log) {
        if (log.getClosingStock() == null || log.getCurrentStock() == null) {
            return 0.0;
        }
        return log.getClosingStock() - log.getCurrentStock();
    }

    @Override
    public List<NonFuelStock> getExpiringStocksInNext10Days() {
        return nonFuelStockRepository.findExpiringStocksInNext10Days();
    }

    @Override
    public List<FuelStock> getAllLowFuelStock() {
        return fuelStockRepository.findAllLowFuel();
    }


@Override
    public Map<String, Object> getAllFuelDetails(Integer petrolPumpId, String date) {
        try {
            if (petrolPumpId == null || date == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<String> fuelTypes = fuelStockRepository.findAllFuelTypesByPumpId(petrolPumpId);
            if (CollectionUtils.isEmpty(fuelTypes)) {
                return Map.of(
                        EfuelConstants.MESSAGE, "No fuel types available for pump",
                        EfuelConstants.STATUS, EfuelConstants.SUCCESS
                );
            }

            List<Map<String, Object>> fuelsList = new ArrayList<>();

            for (String fuelType : fuelTypes) {
                Map<String, Object> fuelData = new LinkedHashMap<>();
                fuelData.put("fuelType", fuelType);

                // 1️⃣ Tank & Fuel Stock Log
                List<String> last30Dates = fuelStockLogRepository.findLast30DaysCreatedDates(
                        petrolPumpId, fuelType,
                        LocalDate.parse(date, DateTimeFormatter.ofPattern("dd-MM-yyyy"))
                                .minusDays(30).format(DateTimeFormatter.ofPattern("dd-MM-yyyy")),
                        date
                );

                System.err.println("Fetched last dates: " + last30Dates.get(0));
                if (CollectionUtils.isNotEmpty(last30Dates)) {
                    System.err.println("Last 30 Dates: " + last30Dates);
                    List<TankAndStockResponse> stockLogs =
                            fuelStockRepository.getTankAndStockByPumpAndFuelAndDate(petrolPumpId, fuelType, last30Dates.get(0));
                    fuelData.put("tank_and_stock", stockLogs);
                } else {
                    fuelData.put("tank_and_stock", List.of());
                }

                // 2️⃣ Meter Reading
                List<Object[]> nozzleResults =
                        nozzleRepository.findNozzleReadingsByPumpIdFuelTypeAndDate(petrolPumpId, fuelType, date);

                if (CollectionUtils.isNotEmpty(nozzleResults)) {
                    Map<String, List<DispensingResponse.NozzleResponse>> grouped = new LinkedHashMap<>();
                    for (Object[] row : nozzleResults) {
                        Integer nozzleId = (Integer) row[1];
                        Double openingReading = row[2] != null ? ((Number) row[2]).doubleValue() : null;
                        Double closingReading = row[3] != null ? ((Number) row[3]).doubleValue() : null;
                        Double saleVolume = row[6] != null ? ((Number) row[6]).doubleValue() : null;
                        Integer nozzleNumber = (Integer) row[10];
                        String fuel = (String) row[11];
                        String unitSerialNo = (String) row[12];

                        DispensingResponse.NozzleResponse nozzleDto = DispensingResponse.NozzleResponse.builder()
                                .id(nozzleId)
                                .nozzleNumber(nozzleNumber)
                                .fuelType(fuel)
                                .openingNozzle(openingReading)
                                .closingNozzle(closingReading)
                                .saleVolume(saleVolume)
                                .build();

                        grouped.computeIfAbsent(unitSerialNo, k -> new ArrayList<>()).add(nozzleDto);
                    }

                    List<DispensingResponse> responses = grouped.entrySet().stream()
                            .map(entry -> DispensingResponse.builder()
                                    .unitSerialNo(entry.getKey())
                                    .nozzles(entry.getValue())
                                    .build())
                            .toList();

                    fuelData.put("meter_reading", responses);
                } else {
                    fuelData.put("meter_reading", List.of());
                }

                // 3️⃣ Yesterday Sales
                List<Object[]> rawResults =
                        saleRepository.findByPetrolPumpIdAndCreatedDate(petrolPumpId, date, fuelType);

                List<SalesData> salesData = rawResults.stream().map(row -> {
                    SalesData data = new SalesData();
                    data.setTankNumber((Integer) row[0]);
                    data.setTestingQuantity((Integer) row[1]);
                    data.setYesterdaysSales(row[2] != null ? ((Number) row[2]).doubleValue() : null);
                    data.setTodaysSales(row[3] != null ? ((Number) row[3]).doubleValue() : null);
                    data.setCumulativeSales(row[4] != null ? ((Number) row[4]).doubleValue() : null);
                    return data;
                }).toList();

                fuelData.put("yesterday_sale", salesData);

                fuelsList.add(fuelData);
            }

            return Map.of(
                    EfuelConstants.MESSAGE, "All fuel details for pump " + petrolPumpId + " on " + date,
                    "fuels", fuelsList,
                    EfuelConstants.STATUS, EfuelConstants.SUCCESS
            );

        } catch (Exception e) {
            log.error("Error fetching all fuel details: {}", e.getMessage(), e);
            throw e;
        }
    }


}
