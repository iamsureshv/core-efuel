//TODO
//package com.efuel.serviceimpl;
//
//import com.efuel.constants.EfuelConstants;
//import com.efuel.input.ProfitAndLossDataInput;
//import com.efuel.input.ProfitAndLossInput;
//import com.efuel.model.ExpenseDetails;
//import com.efuel.model.ProfitLoss;
//import com.efuel.model.ProfitLossData;
//import com.efuel.repository.ExpenseRepository;
//import com.efuel.repository.ProfitAndLossDataRepository;
//import com.efuel.repository.ProfitLossRepository;
//import com.efuel.response.ExpenseDetailsResponse;
//import com.efuel.response.ProfitAndLossResponse;
//import com.efuel.service.ProfitAndLossService;
//import com.efuel.util.EfuelUtil;
//import jakarta.transaction.Transactional;
//import lombok.RequiredArgsConstructor;
//import lombok.extern.slf4j.Slf4j;
//import org.apache.commons.collections4.CollectionUtils;
//import org.apache.poi.ss.usermodel.Row;
//import org.apache.poi.ss.usermodel.Sheet;
//import org.apache.poi.ss.usermodel.Workbook;
//import org.apache.poi.xssf.usermodel.XSSFWorkbook;
//import org.springframework.stereotype.Service;
//
//import java.io.ByteArrayOutputStream;
//import java.io.IOException;
//import java.time.LocalDate;
//import java.time.YearMonth;
//import java.time.format.DateTimeFormatter;
//import java.time.format.DateTimeParseException;
//import java.util.*;
//import java.util.stream.Collectors;
//import java.util.stream.IntStream;
//
//@Slf4j
//@Service
//@RequiredArgsConstructor
//public class ProfitAndLossServiceImpl implements ProfitAndLossService {
//
//    private final ProfitLossRepository profitLossRepository;
//    private final ProfitAndLossDataRepository profitAndLossDataRepository;
//    private final ExpenseRepository expenseRepository;
//
//    @Transactional(rollbackOn = Exception.class)
//    @Override
//    public Map<String, Object> createProfitAndLoss(ProfitAndLossInput profitAndLossInput) {
//        try {
//            if (profitAndLossInput != null){
//                ProfitLoss profitLoss = ProfitLoss.builder()
//                        .petrolPumpId(profitAndLossInput.getPetrolPumpId())
//                        .monthYear(profitAndLossInput.getMonthYear())
//                        .profitAndLoss(profitAndLossInput.getProfitAndLoss())
//                        .build();
//                ProfitLoss saveProfitLoss = profitLossRepository.save(profitLoss);
//
//                List<ProfitLossData> profiLossDataList = new ArrayList<>();
//                for (ProfitAndLossDataInput pnlDataInput : profitAndLossInput.getProfitAndLossDataInputs()){
//                    ProfitLossData profitLossData =  ProfitLossData.builder()
//                            .salesVolume(pnlDataInput.getSalesVolume())
//                            .dealerMargin(profitAndLossInput.getDealerMargin())
//                            .salesMargin(pnlDataInput.getSalesMargin())
//                            .fuelType(pnlDataInput.getFuelType())
//                            .submitDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10))
//                            .profitLossId(saveProfitLoss.getId())
//                            .build();
//                    profiLossDataList.add(profitLossData);
//                }
//                if (profitAndLossInput.getExpense() != null){
//                    ExpenseDetails expenseDetails = ExpenseDetails.builder()
//                            .expenseDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10))
//                            .expenseType(EfuelConstants.Licence_Fee_OMC_Charges)
//                            .totalAmount(profitAndLossInput.getExpense())
//                            .petrolPumpId(profitAndLossInput.getPetrolPumpId())
//                            .build();
//                    expenseRepository.save(expenseDetails);
//                }
//                profitAndLossDataRepository.saveAll(profiLossDataList);
//                return Map.of(EfuelConstants.MESSAGE, "Profit & loss analysis data submitted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            }
//            return Map.of(EfuelConstants.MESSAGE, "Profit & loss analysis data not submitted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//        }catch (Exception e){
//            log.error("Error on creating profit and loss {}", e.getMessage());
//            throw e;
//        }
//    }
//
//    @Override
//    public Map<String, Object> getAvailableLastSixMonths(Integer petrolPumpId) {
//        try {
//            if (petrolPumpId == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            // Generate last 6 months from today in "MMMM-yyyy" format
//            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy", Locale.ENGLISH);
//            List<String> lastSixMonths = IntStream.rangeClosed(0, 5)
//                    .mapToObj(i -> YearMonth.now().minusMonths(i).format(formatter))
//                    .collect(Collectors.toList());
//
//            // Fetch only available months in DB
//            List<String> existingMonths = profitLossRepository.findExistingMonthYears(petrolPumpId, lastSixMonths);
//            if (CollectionUtils.isNotEmpty(existingMonths)){
//                return Map.of(EfuelConstants.MESSAGE, "Available months from last 6 months", "availableMonths", existingMonths, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            }else {
//                return Map.of(EfuelConstants.MESSAGE, "No months available", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            }
//
//        } catch (Exception e) {
//            log.error("Error on getting dates: {}", e.getMessage());
//            throw e;
//        }
//    }
//
////    todo
////    @Override
////    public Map<String, Object> getProfitAndLossDetails(String monthYear) {
////        try {
////            if (monthYear == null){
////                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
////            }
//////            List<ProfitAndLossResponse> responses = profitLossRepository.findByMonthYear(monthYear);
//////            if (CollectionUtils.isNotEmpty(responses)){
//////                return Map.of(EfuelConstants.MESSAGE,"Profit loss details", "profit_loss", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//////            }
////            return Map.of(EfuelConstants.MESSAGE,"No profit loss details found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
////        } catch (Exception e) {
////            log.error("Error on getting profit and loss details : {}", e.getMessage());
////            throw e;
////        }
////    }
//
////    @Override
////    public Map<String, Object> editProfitAndLoss(List<ProfitAndLossInput> profitAndLossInputs) {
////        try {
////            if (CollectionUtils.isNotEmpty(profitAndLossInputs)){
////                for (ProfitAndLossInput input : profitAndLossInputs){
////                    ProfitLoss profitLoss = profitLossRepository.findById(input.getId()).orElseThrow(()-> new RuntimeException("Profit and loss not found"));
////                    profitLoss.setSalesMargin(input.getSalesMargin());
////                    profitLoss.setProfitAndLoss(input.getProfitAndLoss());
////                    profitLossRepository.save(profitLoss);
////                }
////                return Map.of(EfuelConstants.MESSAGE, "Profit and loss updated successfully", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
////            }
////            return Map.of(EfuelConstants.MESSAGE, "Please provide at lest one details to update", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
////        } catch (Exception e) {
////            log.error("Error on editing profit and loss: {}", e.getMessage());
////            throw e;
////        }
////    }
////
////    @Override
////    public byte[] generateExcelForProfitAndLoss(Integer petrolPumpId, String startDate, String endDate) throws IOException {
////        try {
////            if (petrolPumpId == null || startDate == null || endDate == null){
////                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
////            }
////
////            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
////            LocalDate start;
////            LocalDate end;
////
////            try {
////                start = LocalDate.parse(startDate, formatter);
////                end = LocalDate.parse(endDate, formatter);
////            } catch (DateTimeParseException e) {
////                throw new IllegalArgumentException("Dates must be in dd-MM-yyyy format");
////            }
////
////            if (start.isAfter(end)) {
////                throw new IllegalArgumentException("Start date must not be after end date");
////            }
////
////            List<ProfitAndLossResponse> responses = profitLossRepository.fetchProfitLossDataForExport(petrolPumpId, startDate, endDate);
////            try(Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
////                Sheet sheet = workbook.createSheet("Profit and loss Details");
////
////                Row headerRow = sheet.createRow(0);
////                headerRow.createCell(0).setCellValue("FuelType");
////                headerRow.createCell(1).setCellValue("SalesVolume");
////                headerRow.createCell(2).setCellValue("StockVolume");
////                headerRow.createCell(3).setCellValue("SalesMargin");
////                headerRow.createCell(4).setCellValue("DealerMargin");
////                headerRow.createCell(5).setCellValue("Expense");
////                headerRow.createCell(6).setCellValue("ProfitAndLoss");
////                headerRow.createCell(7).setCellValue("date");
////
////                int rowIdx = 1;
////                for (ProfitAndLossResponse response : responses) {
////                    Row row = sheet.createRow(rowIdx++);
////                    row.createCell(0).setCellValue(response.getFuelType());
////                    row.createCell(1).setCellValue(response.getSalesVolume());
////                    row.createCell(2).setCellValue(response.getStockVolume());
////                    row.createCell(3).setCellValue(response.getSalesMargin());
////                    row.createCell(4).setCellValue(response.getDealerMargin());
////                    row.createCell(5).setCellValue(response.getExpense());
////                    row.createCell(6).setCellValue(response.getProfitAndLoss());
////                    row.createCell(7).setCellValue(response.getSubmitDate());
////                }
////                try (ByteArrayOutputStream bos = new ByteArrayOutputStream()) {
////                    workbook.write(bos);
////                    return bos.toByteArray();
////                } finally {
////                    workbook.close();
////                }
////            }
////        }catch (Exception e){
////            log.error("Error on generating excel for profit and loss: {}", e.getMessage());
////            throw e;
////        }
////    }
//

//
//}
