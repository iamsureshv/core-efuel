package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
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
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.time.LocalDate;
import java.time.LocalDateTime;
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
    private  final SaleRepository saleRepository;
    private final UploadImageHelper uploadImageHelper;
    private final DipRepository dipRepository;


    @Value("${shift.upload.path}")
    private String uploadPath;
    @Override
    public Map<String, Object> getFuelStock(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<FuelStockResponse> responses = fuelStockRepository.getAllFuelStock(petrolPumpId);
            if (CollectionUtils.isNotEmpty(responses)){
                return Map.of(EfuelConstants.MESSAGE, "All fuel stock list", "Fuel_stock_list", responses);
            }
            throw new RuntimeException("Fuel stock data not available");
        }catch (Exception e){
            log.error("Error on fetching data for fuel stock {} :",e.getMessage());
            throw e;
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

            // Group by productCategory -> productType -> list of product details
            Map<String, Map<String, List<NonFuelProductResponse>>> groupedMap = responses.stream()
                    .collect(Collectors.groupingBy(
                            NonFuelStockResponse::getProductCategory,
                            Collectors.groupingBy(
                                    NonFuelStockResponse::getProductType,
                                    Collectors.mapping(r -> new NonFuelProductResponse(
                                            r.getId(),
                                            r.getProductName(),
                                            r.getQuantity(),
                                            r.getExpiryDay(),
                                            r.getPrice()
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

    @Override
    public Map<String, Object> createFuelStock(FuelStockInput fuelStockInput) {
        try {
            if (isValidFuelStockInput(fuelStockInput)){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
                FuelStock newFuelStock = FuelStock.builder()
                        .fuelType(fuelStockInput.getFuelType())
//                        .currentStock(fuelStockInput.getCurrentStock())
                        .tankCapacity(fuelStockInput.getTankCapacity())
                        .petrolPumpId(fuelStockInput.getPetrolPumpId())
                        .tankNumber(fuelStockInput.getTankNumber())
                        .status(EfuelConstants.STATUS_ACTIVE)
                        .build();
                FuelStock saveFuelStock = fuelStockRepository.save(newFuelStock);
                FuelStockLog fuelStockLog = new FuelStockLog();
                fuelStockLog.setCurrentStock(fuelStockInput.getCurrentStock());
                fuelStockLog.setClosingStock(fuelStockInput.getClosingStock());
                fuelStockLog.setOpeningStock(fuelStockInput.getOpeningStock());
                fuelStockLog.setFuelStockId(saveFuelStock.getId());
                fuelStockLogRepository.save(fuelStockLog);
                return Map.of(EfuelConstants.MESSAGE,"Fuel stock added successfully");
        } catch (Exception e) {
            log.error("Error on adding stock for non fuel {} :", e.getMessage());
            throw new RuntimeException(e);
        }
    }

    @Override
    public Map<String, Object> updateFuelStock(FuelStockInput fuelStockInput) {
        try {
            if (fuelStockInput.getId() == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            FuelStock fuelStock = fuelStockRepository.findById(fuelStockInput.getId()).orElseThrow(() -> new RuntimeException("Stock not found"));
            Optional.ofNullable(fuelStockInput.getFuelType()).ifPresent(fuelStock::setFuelType);
//            Optional.ofNullable(fuelStockInput.getCurrentStock()).ifPresent(fuelStock::setCurrentStock);
            Optional.ofNullable(fuelStockInput.getTankCapacity()).ifPresent(fuelStock::setTankCapacity);
            Optional.ofNullable(fuelStockInput.getTankNumber()).ifPresent(fuelStock::setTankNumber);
            fuelStockRepository.save(fuelStock);
            return Map.of(EfuelConstants.MESSAGE,"Fuel stock updated successfully");
        }catch (Exception e){
            log.error("Error on updating stock for non fuel {} :", e.getMessage());
            throw new RuntimeException(e);
        }
    }

    @Override
    public Map<String, Object> createNonFuelStock(NonFuelStockInput nonFuelStockInput) {
        try {
            if (isValidNonFuelStockInput(nonFuelStockInput)){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            NonFuelStock oldFuelStock = nonFuelStockRepository.findByProductNameAndPetrolPumpId(nonFuelStockInput.getProductName(), nonFuelStockInput.getPetrolPumpId());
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
                return Map.of(EfuelConstants.MESSAGE, "NonFuel stock added successfully");
            }else {
                throw new RuntimeException("The stock details is already available for this product name "+nonFuelStockInput.getProductName()+" if you want then update the stock");
            }

        }catch (Exception e){
            log.error("Error on adding stock for non-fuel {} :", e.getMessage());
            throw new RuntimeException(e);
        }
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
                FuelStock oldFuelStock = fuelStockRepository.findById(id).orElseThrow(() -> new RuntimeException("Fuel stock not found"));
                oldFuelStock.setStatus(EfuelConstants.STATUS_INACTIVE);
                fuelStockRepository.save(oldFuelStock);
                return Map.of(EfuelConstants.MESSAGE, "Stock removed successfully");
            }
            if (stockType.equalsIgnoreCase(EfuelConstants.NON_FUEL)){
                NonFuelStock oldNonFuelStock = nonFuelStockRepository.findById(id).orElseThrow(() -> new RuntimeException("Fuel stock not found"));
                oldNonFuelStock.setStatus(EfuelConstants.STATUS_INACTIVE);
                nonFuelStockRepository.save(oldNonFuelStock);
                return Map.of(EfuelConstants.MESSAGE, "Stock removed successfully");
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
            List<TankAndStockResponse> response =fuelStockRepository.getTankAndStockByPumpAndFuelAndDate(petrolPumpId, yesterdayDate, fuelType);
            if (CollectionUtils.isNotEmpty(response)){
                return Map.of(EfuelConstants.MESSAGE, "All tank and fuel stock log for specific day", EfuelConstants.FUEL_STOCK_LOG, response, EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No tank and fuel stock log data available", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting tank and fuel stock log {} :", e.getMessage());
            throw e;
        }
    }



//    @Override
//    public Map<String, Object> meeterReading(Integer petrolPumpId, String fuelType, String date) {
//        try {
//            if (petrolPumpId == null || fuelType == null || date == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
////            String formattedDate = date+"%";
//            List<Object[]> results = nozzleRepository.findNozzleReadingsByPumpIdFuelTypeAndDate(petrolPumpId, fuelType, date);
//
//            if (CollectionUtils.isEmpty(results)) {
//                return  Map.of(EfuelConstants.MESSAGE, "No meter reading available");
//            }
//
//            Map<String, List<DispensingResponse.NozzleResponse>> grouped = new LinkedHashMap<>();
//
//            for (Object[] row : results) {
//                NozzleReading nr = (NozzleReading) row[0];
//                Integer nozzleNumber = (Integer) row[1];
//                String fuel = (String) row[2];
//                String unitSerialNo = (String) row[3];
//
//                DispensingResponse.NozzleResponse nozzleDto = DispensingResponse.NozzleResponse.builder()
//                        .id(nr.getNozzleId())
//                        .nozzleNumber(nozzleNumber)
//                        .fuelType(fuel)
//                        .openingNozzle(nr.getOpeningReading())
//                        .closingNozzle(nr.getClosingReading())
//                        .saleVolume(nr.getSaleVolume())
//                        .build();
//
//                grouped.computeIfAbsent(unitSerialNo, k -> new ArrayList<>()).add(nozzleDto);
//            }
//
//            List<DispensingResponse> responses = grouped.entrySet().stream()
//                    .map(entry -> DispensingResponse.builder()
//                            .unitSerialNo(entry.getKey())
//                            .nozzles(entry.getValue())
//                            .build())
//                    .collect(Collectors.toList());
//
//            return Map.of(
//                    EfuelConstants.MESSAGE, "Meter reading for " + date,
//                    "meter reading", responses,
//                    EfuelConstants.STATUS, EfuelConstants.SUCCESS
//            );
//
//        } catch (Exception e) {
//            log.error("Error on getting meter reading: {}", e.getMessage(), e);
//            throw e;
//        }
//    }


@Override
public Map<String, Object> meeterReading(Integer petrolPumpId, String fuelType, String date) {
    try {
        if (petrolPumpId == null || fuelType == null || date == null) {
            throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
        }

        List<Object[]> results = nozzleRepository.findNozzleReadingsByPumpIdFuelTypeAndDate(petrolPumpId, fuelType, date);

        if (CollectionUtils.isEmpty(results)) {
            return Map.of(EfuelConstants.MESSAGE, "No meter reading available");
        }

        Map<String, List<DispensingResponse.NozzleResponse>> grouped = new LinkedHashMap<>();

        for (Object[] row : results) {
            Integer id = (Integer) row[0];
            Integer nozzleId = (Integer) row[1];
            Double openingReading = row[2] != null ? ((Number) row[2]).doubleValue() : null;
            Double closingReading = row[3] != null ? ((Number) row[3]).doubleValue() : null;
            String readingDate = (String) row[4];
            Double saleAmount = row[5] != null ? ((Number) row[5]).doubleValue() : null;
            Double saleVolume = row[6] != null ? ((Number) row[6]).doubleValue() : null;
            Integer fuelSaleId = (Integer) row[7];

            // row[8] and row[9] are timestamps - optional usage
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
                .collect(Collectors.toList());

        return Map.of(
                EfuelConstants.MESSAGE, "Meter reading for " + date,
                "meter reading", responses,
                EfuelConstants.STATUS, EfuelConstants.SUCCESS
        );

    } catch (Exception e) {
        log.error("Error on getting meter reading: {}", e.getMessage(), e);
        throw e;
    }
}


    @Override
    public String saveDailySalesData(DailySalesInput salesInput, MultipartFile imageFile) throws Exception {
        Sale sale = new Sale();
        sale.setPetrolPumpId(salesInput.getPetrolPumpId());
        sale.setCumulativeSales(salesInput.getSales().getCumulativeSales());
        sale.setTodaysSales(salesInput.getSales().getTodaysSales());
        sale.setSaleDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());
        sale.setUserId(salesInput.getUserId());
        sale.setYesterdaySales(salesInput.getSales().getYesterdaySales());
        sale.setTestingQuantity(salesInput.getSales().getTestingQuantity());
        sale.setFuelType(salesInput.getSales().getFuelType());

        if (imageFile != null && !imageFile.isEmpty()) {
            File directory = new File(uploadPath);
            if (!directory.exists()) {
                directory.mkdirs();
            }
            String storedFileName = EfuelUtil.saveFiles(directory, imageFile);
            sale.setDailySalesReport(storedFileName);
        }
        Sale savedSale = saleRepository.save(sale);
        List<Dip> dips = new ArrayList<>();
        for (DipInput dipInput : salesInput.getDipDetails()) {
            Dip dip = new Dip();
            dip.setTankNumber(dipInput.getTankNumber());
            dip.setDip(dipInput.getDip());
            dip.setWaterDip(dipInput.getWaterDip());
            dip.setCreatedTime(LocalDateTime.now());
            dip.setUpdatedTime(LocalDateTime.now());
            dips.add(dip);
        }
        dipRepository.saveAll(dips);
        List<FuelStockLog> fuelStockLogs = new ArrayList<>();
        for (FuelStockInput stockInput : salesInput.getStockDetails()) {
            FuelStockLog stockLog = new FuelStockLog();

            FuelStock fuelStock = fuelStockRepository.findById(stockInput.getId())
                    .orElseThrow(() -> new RuntimeException("FuelStock not found with ID: " + stockInput.getId()));

            stockLog.setFuelStock(fuelStock);
            stockLog.setFuelStockId(stockInput.getId());
            stockLog.setOpeningStock(stockInput.getOpeningStock());
            stockLog.setReceipt(stockInput.getReceipt());
            stockLog.setCurrentStock(stockInput.getCurrentStock());
            stockLog.setClosingStock(stockInput.getClosingStock());
            stockLog.setCreatedTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());
            stockLog.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());
            fuelStockLogs.add(stockLog);
        }
        fuelStockLogRepository.saveAll(fuelStockLogs);
        for (NozzleReadingInput input : salesInput.getMeterReading()) {
            Map<String, Double> nozzleVolumes = new HashMap<>();

            if (input.getNozzle1() != null) nozzleVolumes.put(EfuelConstants.NOZZLE1, input.getNozzle1());
            if (input.getNozzle2() != null) nozzleVolumes.put(EfuelConstants.NOZZLE2, input.getNozzle2());

            for (Map.Entry<String, Double> entry : nozzleVolumes.entrySet()) {
                NozzleReading reading = new NozzleReading();

                Integer nozzleNumber = null;
                if (EfuelConstants.NOZZLE1.equals(entry.getKey())) {
                    nozzleNumber = 1;
                } else if (EfuelConstants.NOZZLE2.equals(entry.getKey())) {
                    nozzleNumber = 2;
                }

                if (nozzleNumber != null) {
                    Nozzle nozzle = nozzleRepository.findByNozzleNumber(nozzleNumber);
                    if (nozzle != null) {
                        reading.setNozzleId(nozzle.getId());
                        reading.setSaleVolume(entry.getValue());
                        reading.setOpeningReading(input.getOpeningNozzleReading());
                        reading.setClosingReading(input.getClosingNozzleReading());
                        reading.setSaleAmount(input.getSaleAmount());
                        reading.setDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());
                        reading.setFuelSaleId(savedSale.getId());
                        reading.setCreatedTime(LocalDateTime.now());
                        reading.setUpdatedTime(LocalDateTime.now());

                        nozzleReadingRepository.save(reading);
                    } else {
                        throw new RuntimeException("Nozzle not found: " + entry.getKey());
                    }
                } else {
                    throw new RuntimeException("Invalid nozzle key: " + entry.getKey());
                }
            }
        }
        return EfuelConstants.SALES_FUEL_SUBMIT;
    }

    @Override
    @Transactional
    public String updateDailySalesData(DailySalesInput salesInput, MultipartFile imageFile) throws Exception {
        Sale existingSale = saleRepository.findByIdAndSaleDate(salesInput.getId(), salesInput.getDate())
                .orElseThrow(() -> new RuntimeException("Sale not found for ID: " + salesInput.getId() + " and Date: " + salesInput.getDate()));

        existingSale.setCumulativeSales(salesInput.getSales().getCumulativeSales());
        existingSale.setTodaysSales(salesInput.getSales().getTodaysSales());
        existingSale.setYesterdaySales(salesInput.getSales().getYesterdaySales());
        existingSale.setTestingQuantity(salesInput.getSales().getTestingQuantity());
        existingSale.setFuelType(salesInput.getSales().getFuelType());

        if (imageFile != null && !imageFile.isEmpty()) {
            File directory = new File(uploadPath);
            if (!directory.exists()) directory.mkdirs();
            String storedFileName = EfuelUtil.saveFiles(directory, imageFile);
            existingSale.setDailySalesReport(storedFileName);
        }

        saleRepository.save(existingSale);

        List<Dip> existingDips = dipRepository.findBySaleId(existingSale.getId());
        for (DipInput dipInput : salesInput.getDipDetails()) {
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

        List<FuelStockLog> existingLogs = fuelStockLogRepository.findByFuelStockId(existingSale.getId());
        for (FuelStockInput input : salesInput.getStockDetails()) {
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

        List<NozzleReading> existingReadings = nozzleReadingRepository.findByFuelSaleId(existingSale.getId());
        for (NozzleReadingInput input : salesInput.getMeterReading()) {
            Map<String, Double> nozzleVolumes = new HashMap<>();
            if (input.getNozzle1() != null) nozzleVolumes.put(EfuelConstants.NOZZLE1, input.getNozzle1());
            if (input.getNozzle2() != null) nozzleVolumes.put(EfuelConstants.NOZZLE2, input.getNozzle2());

            for (Map.Entry<String, Double> entry : nozzleVolumes.entrySet()) {
                Integer nozzleNumber = EfuelConstants.NOZZLE1.equals(entry.getKey()) ? 1 : 2;
                Nozzle nozzle = nozzleRepository.findByNozzleNumber(nozzleNumber);
                if (nozzle == null) throw new RuntimeException("Nozzle not found: " + entry.getKey());

                NozzleReading reading = existingReadings.stream()
                        .filter(r -> r.getNozzleId().equals(nozzle.getId()))
                        .findFirst()
                        .orElse(new NozzleReading());

                reading.setNozzleId(nozzle.getId());
                reading.setSaleVolume(entry.getValue());
                reading.setOpeningReading(input.getOpeningNozzleReading());
                reading.setClosingReading(input.getClosingNozzleReading());
                reading.setSaleAmount(input.getSaleAmount());
                reading.setFuelSaleId(existingSale.getId());
                reading.setCreatedTime(reading.getCreatedTime() == null ? LocalDateTime.now() : reading.getCreatedTime());
                reading.setUpdatedTime(LocalDateTime.now());

                nozzleReadingRepository.save(reading);
            }
        }

        return "Sales report updated successfully";
    }

    private static boolean isValidNonFuelStockInput(NonFuelStockInput nonFuelStockInput) {
        return nonFuelStockInput == null || nonFuelStockInput.getCategory() == null || nonFuelStockInput.getProductType() == null || nonFuelStockInput.getProductName() == null || nonFuelStockInput.getQuantity() == null || nonFuelStockInput.getPrice() == null || nonFuelStockInput.getExpirationDate() == null;
    }

    private static boolean isValidFuelStockInput(FuelStockInput fuelStockInput) {
        return fuelStockInput == null || fuelStockInput.getFuelType() == null || fuelStockInput.getCurrentStock() == null || fuelStockInput.getTankCapacity() == null || fuelStockInput.getPetrolPumpId() == null;
    }

}
