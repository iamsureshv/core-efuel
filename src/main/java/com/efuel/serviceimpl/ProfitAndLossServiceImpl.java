package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ProfitAndLossInput;
import com.efuel.model.ProfitLoss;
import com.efuel.repository.ProfitLossRepository;
import com.efuel.response.ExpenseDetailsResponse;
import com.efuel.response.ProfitAndLossResponse;
import com.efuel.service.ProfitAndLossService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

@Slf4j
@Service
@RequiredArgsConstructor
public class ProfitAndLossServiceImpl implements ProfitAndLossService {

    private final ProfitLossRepository profitLossRepository;

    @Override
    public Map<String, Object> createProfitAndLoss(List<ProfitAndLossInput> profitAndLossInputs) {
        try {
            if (CollectionUtils.isNotEmpty(profitAndLossInputs)){
                List<ProfitLoss> profitLosses = new ArrayList<>();
                for (ProfitAndLossInput input : profitAndLossInputs){
                    ProfitLoss profitLoss = ProfitLoss.builder()
                            .salesVolume(input.getSalesVolume())
                            .stockVolume(input.getStockVolume())
                            .salesMargin(input.getSalesMargin())
                            .dealerMargin(input.getDealerMargin())
                            .expense(input.getExpense())
                            .profitAndLoss(input.getProfitAndLoss())
                            .fuelType(input.getFuelType())
                            .monthYear(input.getMonthYear())
                            .submitDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10))
                            .petrolPumpId(input.getPetrolPumpId())
                            .build();
                    profitLosses.add(profitLoss);
                }
                profitLossRepository.saveAll(profitLosses);
                return Map.of(EfuelConstants.MESSAGE, "Profit and Loss analysis data submitted successfully",EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }else {
                return Map.of(EfuelConstants.MESSAGE, "Please give profit and loss details to add", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
        }catch (Exception e){
            log.error("Error on creating profit and loss {}", e.getMessage());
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
    public Map<String, Object> getProfitAndLossDetails(String monthYear) {
        try {
            if (monthYear == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<ProfitAndLossResponse> responses = profitLossRepository.findByMonthYear(monthYear);
            if (CollectionUtils.isNotEmpty(responses)){
                return Map.of(EfuelConstants.MESSAGE,"Profit loss details", "profit_loss", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE,"No profit loss details found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting profit and loss details : {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public byte[] generateExcelForProfitAndLoss(Integer petrolPumpId, String startDate, String endDate) throws IOException {
        try {
            if (petrolPumpId == null || startDate == null || endDate == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            LocalDate start;
            LocalDate end;

            try {
                start = LocalDate.parse(startDate, formatter);
                end = LocalDate.parse(endDate, formatter);
            } catch (DateTimeParseException e) {
                throw new IllegalArgumentException("Dates must be in dd-MM-yyyy format");
            }

            if (start.isAfter(end)) {
                throw new IllegalArgumentException("Start date must not be after end date");
            }

            List<ProfitAndLossResponse> responses = profitLossRepository.fetchProfitLossDataForExport(petrolPumpId, startDate, endDate);
            try(Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
                Sheet sheet = workbook.createSheet("Profit and loss Details");

                Row headerRow = sheet.createRow(0);
                headerRow.createCell(0).setCellValue("FuelType");
                headerRow.createCell(1).setCellValue("SalesVolume");
                headerRow.createCell(2).setCellValue("StockVolume");
                headerRow.createCell(3).setCellValue("SalesMargin");
                headerRow.createCell(4).setCellValue("DealerMargin");
                headerRow.createCell(5).setCellValue("Expense");
                headerRow.createCell(6).setCellValue("ProfitAndLoss");
                headerRow.createCell(7).setCellValue("date");

                int rowIdx = 1;
                for (ProfitAndLossResponse response : responses) {
                    Row row = sheet.createRow(rowIdx++);
                    row.createCell(0).setCellValue(response.getFuelType());
                    row.createCell(1).setCellValue(response.getSalesVolume());
                    row.createCell(2).setCellValue(response.getStockVolume());
                    row.createCell(3).setCellValue(response.getSalesMargin());
                    row.createCell(4).setCellValue(response.getDealerMargin());
                    row.createCell(5).setCellValue(response.getExpense());
                    row.createCell(6).setCellValue(response.getProfitAndLoss());
                    row.createCell(7).setCellValue(response.getSubmitDate());
                }
                try (ByteArrayOutputStream bos = new ByteArrayOutputStream()) {
                    workbook.write(bos);
                    return bos.toByteArray();
                } finally {
                    workbook.close();
                }
            }
        }catch (Exception e){
            log.error("Error on generating excel for profit and loss: {}", e.getMessage());
            throw e;
        }
    }

}
