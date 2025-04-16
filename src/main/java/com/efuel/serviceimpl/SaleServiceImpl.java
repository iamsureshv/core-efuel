package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.NozzleReadingInput;
import com.efuel.input.SaleCalculationInput;
import com.efuel.model.FuelSale;
import com.efuel.model.NonFuelSale;
import com.efuel.model.NozzleReading;
import com.efuel.model.Sale;
import com.efuel.repository.FuelSaleRepository;
import com.efuel.repository.NonFuelSaleRepository;
import com.efuel.repository.NozzleReadingRepository;
import com.efuel.service.SaleService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Slf4j
@RequiredArgsConstructor
@Service
public class SaleServiceImpl implements SaleService {

    private final UploadImageHelper uploadImageHelper;
    private final FuelSaleRepository fuelSaleRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;


    //todo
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
