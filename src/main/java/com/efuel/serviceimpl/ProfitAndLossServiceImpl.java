package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.FuelRevenue;
import com.efuel.model.NonFuelRevenue;
import com.efuel.model.ProfitLoss;
import com.efuel.model.ProfitLossExpense;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.ProfitAndLossService;
import com.itextpdf.io.source.ByteArrayOutputStream;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

@Slf4j
@Service
@RequiredArgsConstructor
public class ProfitAndLossServiceImpl implements ProfitAndLossService {

    private final ProfitLossRepository profitLossRepository;
    private final FuelRevenueRepository fuelRevenueRepository;
    private final NonFuelRevenueRepository nonFuelRevenueRepository;
    private final ProfitLossExpenseRepository profitLossExpenseRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;
    private final ExpenseRepository expenseRepository;

    @Override
    public Map<String, Object> getRequiredDataForProfitLoss(Integer petrolPumpId, String monthYear) {
        try {
            if (petrolPumpId == null || monthYear == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<FuelResponseForProfitLoss> fuelResponseForProfitLosses = nozzleReadingRepository.getFuelSalesByPumpAndMonth(petrolPumpId, monthYear);
            List<NonFuelResponseForProfitLoss> nonFuelResponseForProfitLosses = nonFuelSaleRepository.getNonFuelSalesByPumpAndMonth(petrolPumpId, monthYear);
            List<ExpenseResponseForProfitLoss> expenseResponseForProfitLosses = expenseRepository.getMonthlyExpensesByPumpAndMonth(petrolPumpId, monthYear);
            ProfitLossRequiredDataResponse profitLossRequiredDataResponse = new ProfitLossRequiredDataResponse();

            profitLossRequiredDataResponse.setNonFuelResponseForProfitLoss(nonFuelResponseForProfitLosses);
            profitLossRequiredDataResponse.setFuelResponseForProfitLoss(fuelResponseForProfitLosses);
            profitLossRequiredDataResponse.setExpenseResponseForProfitLoss(expenseResponseForProfitLosses);
            System.err.println(fuelResponseForProfitLosses.size());
            return Map.of(EfuelConstants.MESSAGE, "all required data for profit and loss", "data", profitLossRequiredDataResponse, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting required details for profit and loss: {}", e.getMessage());
            throw e;
        }
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> createProfitAndLoss(ProfitLossInput profitLossInput) {
        try {
            if (profitLossInput == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            ProfitLoss oldProfitLoss = profitLossRepository.findByPetrolPumpIdAndMonthYear(profitLossInput.getPetrolPumpId(), profitLossInput.getMonthYear());
            if (oldProfitLoss != null){
                throw new RuntimeException(EfuelConstants.YOU_ALREADY_ADDED_PROFIT_AND_LOSS_ANALYSIS_FOR_THIS_MONTH_AND_YEAR +profitLossInput.getMonthYear());
            }

            ProfitLoss profitLoss = ProfitLoss.builder()
                    .monthYear(profitLossInput.getMonthYear())
                    .dealerMargin(profitLossInput.getDealerMargin())
                    .petrolPumpId(profitLossInput.getPetrolPumpId())
                    .miscellaneous(profitLossInput.getMiscellaneous())
                    .totalFuelRevenue(profitLossInput.getTotalFuelRevenue())
                    .totalNonFuelRevenue(profitLossInput.getNonFuelRevenue())
                    .totalExpense(profitLossInput.getTotalExpense())
                    .profitAndLoss(profitLossInput.getTotalProfitAndLoss())
                    .build();

            ProfitLoss saveProfitLoss = profitLossRepository.save(profitLoss);
            List<FuelRevenue> fuelRevenues = new ArrayList<>();
            for (FuelRevenueInput input : profitLossInput.getFuelRevenueInputs()){
                FuelRevenue fuelRevenue = FuelRevenue.builder()
                        .profitLossId(saveProfitLoss.getId())
                        .fuelType(input.getFuelType())
                        .salesVolume(input.getSalesVolume())
                        .salesMargin(input.getSalesMargin())
                        .build();
                fuelRevenues.add(fuelRevenue);
            }
            fuelRevenueRepository.saveAll(fuelRevenues);

            List<NonFuelRevenue> nonFuelRevenues = new ArrayList<>();
            for (NonFuelRevenueInput input : profitLossInput.getNonFuelRevenueInputs()){
                NonFuelRevenue nonFuelRevenue =  NonFuelRevenue.builder()
                        .profitLossId(saveProfitLoss.getId())
                        .amount(input.getAmount())
                        .productType(input.getProductType())
                        .build();
                nonFuelRevenues.add(nonFuelRevenue);
            }
            nonFuelRevenueRepository.saveAll(nonFuelRevenues);

            List<ProfitLossExpense> profitLossExpenses = new ArrayList<>();
            for (ProfitLossExpenseInput input : profitLossInput.getProfitLossExpenseInputs()){
                ProfitLossExpense profitLossExpense = ProfitLossExpense.builder()
                        .expenseType(input.getExpenseType())
                        .expenseAmount(input.getExpenseAmount())
                        .profitLossId(saveProfitLoss.getId())
                        .build();
                profitLossExpenses.add(profitLossExpense);
            }
            profitLossExpenseRepository.saveAll(profitLossExpenses);


            return Map.of(EfuelConstants.MESSAGE, "Profit and loss analysis data submitted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on creating profit and loss : {}", e.getMessage());
            throw e;
        }
    }


    @Override
    public Map<String, Object> getAvailableLastSixMonths(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            // Generate last 6 months from today in "MMMM-yyyy" format
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy", Locale.ENGLISH);
            List<String> lastSixMonths = IntStream.rangeClosed(0, 5)
                    .mapToObj(i -> YearMonth.now().minusMonths(i).format(formatter))
                    .collect(Collectors.toList());

            // Fetch only available months in DB
            List<String> existingMonths = profitLossRepository.findExistingMonthYears(petrolPumpId, lastSixMonths);
            if (CollectionUtils.isNotEmpty(existingMonths)){
                return Map.of(EfuelConstants.MESSAGE, "Available months from last 6 months", "availableMonths", existingMonths, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }else {
                return Map.of(EfuelConstants.MESSAGE, "No months available", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }

        } catch (Exception e) {
            log.error("Error on getting dates: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getProfitAndLossDetails(Integer petrolPumpId, String monthYear) {
        try {
            if (petrolPumpId == null || monthYear == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            ProfitAndLossResponse response = profitLossRepository.getProfitAndLoss(petrolPumpId, monthYear);
            if (response != null){
                response.setFuelResponseForProfitLosses(fuelRevenueRepository.findByProfitLossId(response.getId()));
                response.setNonFuelResponseForProfitLosses(nonFuelRevenueRepository.findByProfitLossId(response.getId()));
                response.setExpenseResponseForProfitLosses(profitLossExpenseRepository.findByProfitLossId(response.getId()));
                return Map.of(EfuelConstants.MESSAGE, "Profit and loss details", "data",response, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "Profit and loss details not found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting profit and loss details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> editProfitAndLoss(ProfitLossInput profitLossInput) {
        try {
            if (profitLossInput == null || profitLossInput.getId() == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            ProfitLoss profitLoss = profitLossRepository.findById(profitLossInput.getId()).orElseThrow(()-> new RuntimeException("No profit and loss found"));
            Optional.ofNullable(profitLossInput.getDealerMargin()).ifPresent(profitLoss::setDealerMargin);
            Optional.ofNullable(profitLossInput.getMiscellaneous()).ifPresent(profitLoss::setMiscellaneous);


            List<ProfitLossExpenseInput> expenseInputs = profitLossInput.getProfitLossExpenseInputs();
            if (expenseInputs != null && !expenseInputs.isEmpty()) {
                for (ProfitLossExpenseInput expenseInput : expenseInputs) {
                    if (expenseInput.getId() != null) {
                        // Update existing expense
                        ProfitLossExpense existingExpense = profitLossExpenseRepository.findById(expenseInput.getId())
                                .orElseThrow(() -> new RuntimeException("No profit loss expense found with id: " + expenseInput.getId()));
                        Optional.ofNullable(expenseInput.getExpenseAmount()).ifPresent(existingExpense::setExpenseAmount);
                        Optional.ofNullable(expenseInput.getExpenseType()).ifPresent(existingExpense::setExpenseType);
                        profitLossExpenseRepository.save(existingExpense);
                    } else if (expenseInput.getExpenseAmount() != null && expenseInput.getExpenseType() != null) {
                        // Create new expense
                        ProfitLossExpense newExpense = new ProfitLossExpense();
                        newExpense.setProfitLossId(profitLoss.getId());
                        newExpense.setExpenseAmount(expenseInput.getExpenseAmount());
                        newExpense.setExpenseType(expenseInput.getExpenseType());
                        profitLossExpenseRepository.save(newExpense);
                    }
                }
                Optional.ofNullable(profitLossInput.getTotalProfitAndLoss()).ifPresent(profitLoss::setProfitAndLoss);
                Optional.ofNullable(profitLossInput.getTotalFuelRevenue()).ifPresent(profitLoss::setProfitAndLoss);
                Optional.ofNullable(profitLossInput.getTotalExpense()).ifPresent(profitLoss::setTotalExpense);
                profitLossRepository.save(profitLoss);

            }
            return Map.of(EfuelConstants.MESSAGE, "Profit and loss data updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on updating profit and loss: {}", e.getMessage());
            throw e;
        }
    }


    @Override
    public ByteArrayInputStream generateProfitLossExcel(String startMonthYear, String endMonthYear, Integer petrolPumpId) {
        try {
            if (startMonthYear == null || endMonthYear == null || petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<Object[]> results = profitLossRepository.findProfitLossBetweenMonthYearNative(startMonthYear, endMonthYear, petrolPumpId);

            if (results == null || results.isEmpty()) {
                throw new RuntimeException(EfuelConstants.NO_PROFIT_LOSS_AVAILABLE_FOR_THIS_SELECTED_MONTH_RANGE);
            }

            List<ProfitLossExcelResponse> data = results.stream().map(row -> new ProfitLossExcelResponse(
                    (String) row[0],
                    row[1] != null ? ((Number) row[1]).doubleValue() : 0.0,
                    row[2] != null ? ((Number) row[2]).doubleValue() : 0.0,
                    row[3] != null ? ((Number) row[3]).doubleValue() : 0.0,
                    row[4] != null ? ((Number) row[4]).doubleValue() : 0.0
            )).toList();

            try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
                Sheet sheet = workbook.createSheet("Profit & Loss");

                // Header
                String[] headers = {"Month-Year", "Profit & Loss", "Total Expense", "Fuel Revenue", "Non-Fuel Revenue"};
                Row headerRow = sheet.createRow(0);
                for (int i = 0; i < headers.length; i++) {
                    Cell cell = headerRow.createCell(i);
                    cell.setCellValue(headers[i]);
                }

                // Data Rows
                int rowIdx = 1;
                for (ProfitLossExcelResponse pl : data) {
                    Row row = sheet.createRow(rowIdx++);
                    row.createCell(0).setCellValue(pl.getMonthYear());
                    row.createCell(1).setCellValue(pl.getProfitAndLoss());
                    row.createCell(2).setCellValue(pl.getTotalExpense());
                    row.createCell(3).setCellValue(pl.getTotalFuelRevenue());
                    row.createCell(4).setCellValue(pl.getTotalNonFuelRevenue());
                }

                workbook.write(out);
                return new ByteArrayInputStream(out.toByteArray());
            } catch (IOException e) {
                throw new RuntimeException("Failed to generate Excel report", e);
            }
        } catch (RuntimeException e) {
            log.error("Error on generating excel report: {}", e.getMessage());
            throw e;
        }
    }

//    todo
//    @Override
//    public Map<String, Object> getProfitAndLossDetails(String monthYear) {
//        try {
//            if (monthYear == null){
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
////            List<ProfitAndLossResponse> responses = profitLossRepository.findByMonthYear(monthYear);
////            if (CollectionUtils.isNotEmpty(responses)){
////                return Map.of(EfuelConstants.MESSAGE,"Profit loss details", "profit_loss", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
////            }
//            return Map.of(EfuelConstants.MESSAGE,"No profit loss details found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//        } catch (Exception e) {
//            log.error("Error on getting profit and loss details : {}", e.getMessage());
//            throw e;
//        }
//    }

//    @Override
//    public Map<String, Object> editProfitAndLoss(List<ProfitAndLossInput> profitAndLossInputs) {
//        try {
//            if (CollectionUtils.isNotEmpty(profitAndLossInputs)){
//                for (ProfitAndLossInput input : profitAndLossInputs){
//                    ProfitLoss profitLoss = profitLossRepository.findById(input.getId()).orElseThrow(()-> new RuntimeException("Profit and loss not found"));
//                    profitLoss.setSalesMargin(input.getSalesMargin());
//                    profitLoss.setProfitAndLoss(input.getProfitAndLoss());
//                    profitLossRepository.save(profitLoss);
//                }
//                return Map.of(EfuelConstants.MESSAGE, "Profit and loss updated successfully", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
//            }
//            return Map.of(EfuelConstants.MESSAGE, "Please provide at lest one details to update", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
//        } catch (Exception e) {
//            log.error("Error on editing profit and loss: {}", e.getMessage());
//            throw e;
//        }
//    }
//
//    @Override
//    public byte[] generateExcelForProfitAndLoss(Integer petrolPumpId, String startDate, String endDate) throws IOException {
//        try {
//            if (petrolPumpId == null || startDate == null || endDate == null){
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//            LocalDate start;
//            LocalDate end;
//
//            try {
//                start = LocalDate.parse(startDate, formatter);
//                end = LocalDate.parse(endDate, formatter);
//            } catch (DateTimeParseException e) {
//                throw new IllegalArgumentException("Dates must be in dd-MM-yyyy format");
//            }
//
//            if (start.isAfter(end)) {
//                throw new IllegalArgumentException("Start date must not be after end date");
//            }
//
//            List<ProfitAndLossResponse> responses = profitLossRepository.fetchProfitLossDataForExport(petrolPumpId, startDate, endDate);
//            try(Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
//                Sheet sheet = workbook.createSheet("Profit and loss Details");
//
//                Row headerRow = sheet.createRow(0);
//                headerRow.createCell(0).setCellValue("FuelType");
//                headerRow.createCell(1).setCellValue("SalesVolume");
//                headerRow.createCell(2).setCellValue("StockVolume");
//                headerRow.createCell(3).setCellValue("SalesMargin");
//                headerRow.createCell(4).setCellValue("DealerMargin");
//                headerRow.createCell(5).setCellValue("Expense");
//                headerRow.createCell(6).setCellValue("ProfitAndLoss");
//                headerRow.createCell(7).setCellValue("date");
//
//                int rowIdx = 1;
//                for (ProfitAndLossResponse response : responses) {
//                    Row row = sheet.createRow(rowIdx++);
//                    row.createCell(0).setCellValue(response.getFuelType());
//                    row.createCell(1).setCellValue(response.getSalesVolume());
//                    row.createCell(2).setCellValue(response.getStockVolume());
//                    row.createCell(3).setCellValue(response.getSalesMargin());
//                    row.createCell(4).setCellValue(response.getDealerMargin());
//                    row.createCell(5).setCellValue(response.getExpense());
//                    row.createCell(6).setCellValue(response.getProfitAndLoss());
//                    row.createCell(7).setCellValue(response.getSubmitDate());
//                }
//                try (ByteArrayOutputStream bos = new ByteArrayOutputStream()) {
//                    workbook.write(bos);
//                    return bos.toByteArray();
//                } finally {
//                    workbook.close();
//                }
//            }
//        }catch (Exception e){
//            log.error("Error on generating excel for profit and loss: {}", e.getMessage());
//            throw e;
//        }
//    }



}
