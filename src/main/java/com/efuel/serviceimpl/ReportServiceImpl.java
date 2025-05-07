package com.efuel.serviceimpl;

import com.efuel.input.CSOReportDetailsInput;
import com.efuel.input.CSOReportInput;
import com.efuel.model.CSOReport;
import com.efuel.model.FuelStockLog;
import com.efuel.model.ReportPetrolPump;
import com.efuel.model.SalesCalculation;
import com.efuel.repository.FuelStockLogRepository;
import com.efuel.repository.ReportPetrolPumpRepository;
import com.efuel.repository.ReportRepository;
import com.efuel.repository.SalesCalculationRepository;
import com.efuel.response.CSODetailResponse;
import com.efuel.response.CSOReportResponse;
import com.efuel.response.StockReportResponse;
import com.efuel.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportServiceImpl implements ReportService {

    private final FuelStockLogRepository fuelStockLogRepository;
    private  final SalesCalculationRepository salesCalculationRepository;
    private final ReportRepository reportRepository;
    private final ReportPetrolPumpRepository reportPetrolPumpRepository;

    public List<Map<String, Object>> getMonthList() {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        Map<String, List<String>> monthMap = new LinkedHashMap<>();
        Month[] months = Month.values();
        for (Month month : months) {
            monthMap.put(month.getDisplayName(TextStyle.FULL, Locale.ENGLISH), new ArrayList<>());
        }

        List<CSOReport> reports = reportRepository.findAll();
        for (CSOReport report : reports) {
            try {
                LocalDate fromDate = LocalDate.parse(report.getFromDate(), formatter);
                String monthName = fromDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
                monthMap.get(monthName).add(report.getSerialNo());
            } catch (Exception e) {
                System.err.println("Invalid date format: " + report.getFromDate());
            }
        }
        List<Map<String, Object>> response = new ArrayList<>();
        for (Map.Entry<String, List<String>> entry : monthMap.entrySet()) {
            Map<String, Object> item = new HashMap<>();
            item.put("month", entry.getKey());
            item.put("serialNos", entry.getValue().isEmpty() ? null : entry.getValue());
            response.add(item);
        }

        return response;
    }

    @Override
    public List<StockReportResponse> getStockReport(LocalDate fromDate, LocalDate toDate) {
        DateTimeFormatter dateTimeFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

        List<FuelStockLog> allLogs = fuelStockLogRepository.findAll();
        List<SalesCalculation> salesCalculations = salesCalculationRepository.findAll(); // FIX: Fetch sales data

        Map<String, StockReportResponse> groupedByFuelType = new HashMap<>();

        allLogs.stream()
                .filter(log -> {
                    try {
                        LocalDateTime createdDateTime = LocalDateTime.parse(log.getCreatedTime(), dateTimeFormatter);
                        LocalDate createdDate = createdDateTime.toLocalDate();
                        return !createdDate.isBefore(fromDate) && !createdDate.isAfter(toDate);
                    } catch (Exception e) {
                        return false;
                    }
                })
                .forEach(log -> {
                    String fuelType = log.getFuelStock() != null ? log.getFuelStock().getFuelType() : "Unknown";

                    StockReportResponse response = groupedByFuelType.getOrDefault(fuelType, new StockReportResponse());

                    double openingStock = log.getOpeningStock() != null ? log.getOpeningStock() : 0.0;
                    double receipt = log.getReceipt() != null ? log.getReceipt() : 0.0;
                    double total = openingStock + receipt;

                    double saleStock = salesCalculations.stream()
                            .filter(s -> s.getTankNumber() != null && s.getTankNumber().equals(log.getTankNumber()))
                            .map(s -> s.getCumulativeSales() != null ? s.getCumulativeSales() : 0.0)
                            .findFirst()
                            .orElse(0.0);

                    double balance = total - saleStock;

                    if (response.getOpeningStock() == null) response.setOpeningStock(0.0);
                    if (response.getReceipt() == null) response.setReceipt(0.0);
                    if (response.getSaleStock() == null) response.setSaleStock(0.0);
                    if (response.getTotal() == null) response.setTotal(0.0);
                    if (response.getBalance() == null) response.setBalance(0.0);

                    response.setFuelType(fuelType);
                    response.setOpeningStock(response.getOpeningStock() + openingStock);
                    response.setReceipt(response.getReceipt() + receipt);
                    response.setSaleStock(response.getSaleStock() + saleStock);
                    response.setTotal(response.getTotal() + total);
                        response.setBalance(response.getBalance() + balance);

                    groupedByFuelType.put(fuelType, response);
                });

        List<String> fuelTypesToMultiply = Arrays.asList("MS", "HSD", "XP 95", "XG");
        fuelTypesToMultiply.forEach(fuelType -> {
            if (groupedByFuelType.containsKey(fuelType)) {
                StockReportResponse response = groupedByFuelType.get(fuelType);
                response.setOpeningStock(response.getOpeningStock() * 15);
                response.setReceipt(response.getReceipt() * 15);
                response.setTotal(response.getTotal() * 15);
                response.setSaleStock(response.getSaleStock() * 15);
                response.setBalance(response.getBalance() * 15);
            }
        });

        return new ArrayList<>(groupedByFuelType.values());
    }

    @Override
    public String createReport(CSOReportInput requestInput) {
        if (requestInput == null
                || requestInput.getFromDate() == null || requestInput.getFromDate().isBlank()
                || requestInput.getToDate() == null || requestInput.getToDate().isBlank()
                || requestInput.getSerialNumber() == null || requestInput.getSerialNumber().isBlank()
                || requestInput.getCsoReportDetails() == null || requestInput.getCsoReportDetails().isEmpty()
                || requestInput.getPetrolPumpId() == null) {
            return "Invalid input data";
        }

        List<CSOReport> existingReports = reportRepository.findByFromDateAndToDate(
                requestInput.getFromDate(), requestInput.getToDate());

        if (existingReports != null && !existingReports.isEmpty()) {
            return "CSO report already submitted for this date range";
        }

        List<CSOReport> reports = new ArrayList<>();
        for (CSOReportDetailsInput details : requestInput.getCsoReportDetails()) {
            if (details.getFuelType() == null || details.getFuelType().isBlank()
                    || details.getShortage() == null || details.getShortage() < 0) {
                return "Invalid fuel type or shortage value";
            }

            CSOReport report = new CSOReport();
            report.setFromDate(requestInput.getFromDate());
            report.setToDate(requestInput.getToDate());
            report.setSerialNo(requestInput.getSerialNumber());
            report.setOpeningStock(details.getOpeningStock());
            report.setFuelType(details.getFuelType());
            report.setSales(details.getSales());
            report.setReceipt(details.getReceipt());
            report.setShortage(details.getShortage());
            report.setBalance(details.getBalance());
            report.setTotal(details.getTotal());

            reports.add(report);
        }

        List<CSOReport> savedReports = reportRepository.saveAll(reports);

        for (CSOReport report : savedReports) {
            ReportPetrolPump mapping = new ReportPetrolPump();
            mapping.setReportId(report.getId());
            mapping.setPetrolPumpId(requestInput.getPetrolPumpId());
            reportPetrolPumpRepository.save(mapping);
        }

        return "CSO report created successfully";
    }

    @Override
    public CSOReportResponse getCsoReportByPumpAndSerialNo(Integer petrolPumpId, String serialNo) {
        List<CSOReport> reports = reportRepository.findBySerialNo(serialNo);
        if (reports.isEmpty()) return null;

        List<CSOReport> filteredReports = reports.stream()
                .filter(report -> reportPetrolPumpRepository.existsByPetrolPumpIdAndReportId(petrolPumpId, report.getId()))
                .toList();

        if (filteredReports.isEmpty()) return null;

        CSOReport base = filteredReports.get(0);

        CSOReportResponse response = new CSOReportResponse();
        response.setFromDate(base.getFromDate());
        response.setToDate(base.getToDate());
        response.setSerialNumber(Double.valueOf(base.getSerialNo()));

        List<CSODetailResponse> detailList = filteredReports.stream().map(r -> {
            CSODetailResponse detail = new CSODetailResponse();
            detail.setFuelType(r.getFuelType());
            detail.setShortage(r.getShortage());
            detail.setBalance(r.getBalance());
            detail.setTotal(r.getTotal());
            detail.setOpeningStock(r.getOpeningStock());
            detail.setReceipt(r.getReceipt());
            detail.setSale(r.getSales());
            return detail;
        }).collect(Collectors.toList());

        response.setCsoDetailResponse(detailList);
        return response;
    }

    @Override
    public String updateCsoReport(String serialNo, CSOReportInput requestInput) {
        List<CSOReport> reportList = reportRepository.findBySerialNo(serialNo);

        if (reportList == null || reportList.isEmpty()) {
            return "No CSO report found with serial number: " + serialNo;
        }
        List<CSOReportDetailsInput> inputDetails = requestInput.getCsoReportDetails();

        if (inputDetails.size() != reportList.size()) {
            return "Mismatch in number of records to update.";
        }

        for (int i = 0; i < reportList.size(); i++) {
            CSOReport report = reportList.get(i);
            CSOReportDetailsInput input = inputDetails.get(i);
            report.setSerialNo(requestInput.getSerialNumber());
            report.setFuelType(input.getFuelType());
            report.setTotal(input.getTotal());
            report.setBalance(input.getBalance());
            report.setShortage(input.getShortage());
            report.setFromDate(requestInput.getFromDate());
            report.setToDate(requestInput.getToDate());
        }
        reportRepository.saveAll(reportList);

        return "CSO report updated successfully";
    }


}
