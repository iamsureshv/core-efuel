package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.DailySaleRegisterInput;
import com.efuel.input.NozzleReadingInput;
import com.efuel.input.SaleCalculationInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.SaleDateWithUserResponse;
import com.efuel.service.SaleService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;
import org.springframework.util.ObjectUtils;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@RequiredArgsConstructor
@Service
public class SaleServiceImpl implements SaleService {

    private final UploadImageHelper uploadImageHelper;
    private final FuelSaleRepository fuelSaleRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;
    private final TankRepository tankRepository;
    private final DipRepository dipRepository;
    private final FuelStockRepository fuelStockRepository;
    private final SaleRepository saleRepository;

    @Override
    public Map<String, Object> createDailySaleRegister(DailySaleRegisterInput dailySaleRegisterInput) {
        try {
            if (dailySaleRegisterInput == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<Tank> tanks = tankRepository.findByPetrolPumpIdAndFuelType(dailySaleRegisterInput.getPetrolPumpId(), dailySaleRegisterInput.getFuelType());
            if (CollectionUtils.isNotEmpty(tanks)){
                List<Dip> dips = tanks.stream()
                        .flatMap(tank -> dailySaleRegisterInput.getDipInputs().stream()
                                .map(dipInput -> Dip.builder()
                                        .tankId(tank.getId())
                                        .dip(dipInput.getDip())
                                        .waterDip(dipInput.getWaterDip())
                                        .build())
                        )
                        .collect(Collectors.toList());
                dipRepository.saveAll(dips);
            }

            List<FuelStock> fuelStocks = fuelStockRepository.findAllFuelStockByPetrolPumpIdAndFuelType(dailySaleRegisterInput.getPetrolPumpId(), dailySaleRegisterInput.getFuelType());
            if (CollectionUtils.isNotEmpty(fuelStocks)){

            }
        } catch (Exception e) {
            log.error("Error in register daily sales: {}", e.getMessage());
            throw e;
        }
        return Map.of();
    }

    @Override
    public Map<String, Object> getYesterDaySale(Integer petrolPumpId, String saleDate, String fuelType) {
        try {
            if (petrolPumpId == null || saleDate == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Sale sale = saleRepository.findByPetrolPumpIdAndCreatedDate(petrolPumpId,saleDate,fuelType);
            if (sale != null && !ObjectUtils.isEmpty(sale)){
                return Map.of(EfuelConstants.MESSAGE, "Yesterday sell details", "sale", sale, EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            }

            throw new RuntimeException("Sales not found");
        } catch (Exception e) {
            log.error("Error in getting yesterday sales: {}", e.getMessage());
            throw e;
        }
    }



    @Override
    public Map<String, Object> getAllSaleMonthYearWithDates(Integer petrolPumpId) {
        try {
            Set<SaleDateWithUserResponse> dates = saleRepository.getAllFuelSoldDatesWithUserName(petrolPumpId);

            // Input formatter to parse date-time string from DB
            DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            // Output formatter for response: only date part
            DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

            List<SaleDateWithUserResponse> sortedDates = dates.stream()
                    .filter(dto -> dto.getFullName() != null && !dto.getFullName().isBlank())
                    .sorted(Comparator.comparing(dto -> LocalDateTime.parse(dto.getSaleDate(), inputFormatter)))
                    .toList();

            String monthYear = "";
            if (!sortedDates.isEmpty()) {
                LocalDate referenceDate = LocalDateTime.parse(sortedDates.get(0).getSaleDate(), inputFormatter).toLocalDate();
                monthYear = referenceDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH)
                        + " " + referenceDate.getYear();
            }

            List<Map<String, String>> dateList = new ArrayList<>();
            for (SaleDateWithUserResponse dto : sortedDates) {
                Map<String, String> dateEntry = new LinkedHashMap<>();
                LocalDateTime parsedDate = LocalDateTime.parse(dto.getSaleDate(), inputFormatter);
                dateEntry.put("date", parsedDate.toLocalDate().format(outputFormatter)); // only date part
                dateEntry.put("fullName", dto.getFullName());
                dateList.add(dateEntry);
            }

            Map<String, Object> monthBlock = new LinkedHashMap<>();
            monthBlock.put("month", monthYear);
            monthBlock.put("date_list", dateList);

            Map<String, Object> response = new LinkedHashMap<>();
            response.put("all_date_with_month", monthBlock);

            return response;
        } catch (Exception e) {
            log.error("Error on getting sale month and date list: {}", e.getMessage(), e);
            throw e;
        }
    }



    @Override
    public Map<String, Object> getAllSalesByDateAndFuelType(String date, String fuelType) {
        return Map.of();
    }


//    todo
//    @Transactional(rollbackOn = Exception.class)
//    @Override
//    public Map<String, Object> createSaleCalculation(String saleCalculationRequest, MultipartFile dispensingUnitReceipt) throws Exception {
//        try {
//            if (saleCalculationRequest == null){
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//            SaleCalculationInput input = EfuelUtil.convertToJson(saleCalculationRequest, SaleCalculationInput.class);
//            if (input == null){
//                throw new RuntimeException("parsing error");
//            }
//            String receiptName = uploadImageHelper.uploadImages(List.of(dispensingUnitReceipt)).getFileNames().get(0);
//            FuelSale fuelSale = FuelSale.builder()
//                    .receiptCopy(receiptName)
//                    .date(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString()).build();
//            FuelSale saveFuelSale = fuelSaleRepository.save(fuelSale);
//            List<NozzleReading> nozzleReadings = new ArrayList<>();
//            for (NozzleReadingInput nozzleReadingInput : input.getNozzleReadingInputs()){
//                NozzleReading nozzleReading = NozzleReading.builder()
//                        .openingReading(nozzleReadingInput.getOpeningNozzleReading())
//                        .closingReading(nozzleReadingInput.getClosingNozzleReading())
//                        .date(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
//                        .saleAmount(nozzleReadingInput.getSaleAmount())
//                        .saleVolume(nozzleReadingInput.getSalesVolume())
//                        .fuelSaleId(saveFuelSale.getId())
//                        .build();
//                nozzleReadings.add(nozzleReading);
//            }
//            List<NozzleReading> saveNozzleReadings = nozzleReadingRepository.saveAll(nozzleReadings);
//
//            List<NonFuelSale> nonFuelSale = nonFuelSaleRepository.getBySoldDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());
//
//
//            Sale sale = new Sale();
//            sale.setFuelSaleId(saveFuelSale.getId());
////            sale.setNonFuelSaleId(nonFuelSale.);
//
//            return Map.of();
//        } catch (Exception e) {
//            log.error("error on creating sales calculation: {}", e.getMessage());
//            throw e;
//        }
//
//    }
}
