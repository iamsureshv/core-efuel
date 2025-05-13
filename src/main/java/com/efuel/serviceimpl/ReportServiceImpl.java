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
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy"); // Fix: Correct date format
        Map<String, Set<String>> monthMap = new LinkedHashMap<>(); // Changed to Set for uniqueness

        // Initialize month map
        for (Month month : Month.values()) {
            monthMap.put(month.getDisplayName(TextStyle.FULL, Locale.ENGLISH), new LinkedHashSet<>()); // Ensures unique serial numbers
        }

        List<CSOReport> reports = reportRepository.findAll();
        for (CSOReport report : reports) {
            try {
                String reportDateStr = report.getFromDate();
                if (reportDateStr != null && !reportDateStr.trim().isEmpty()) { // Added null check
                    LocalDate fromDate = LocalDate.parse(reportDateStr, formatter);
                    String monthName = fromDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);

                    // Debugging
                    System.out.println("Parsed Date: " + reportDateStr + ", Month: " + monthName);

                    monthMap.get(monthName).add(report.getSerialNo()); // Ensures unique values
                } else {
                    System.err.println("Invalid or empty date: " + reportDateStr);
                }
            } catch (Exception e) {
                System.err.println("Error parsing date: " + report.getFromDate() + " - " + e.getMessage());
            }
        }

        // Convert to response format
        List<Map<String, Object>> response = new ArrayList<>();
        for (Map.Entry<String, Set<String>> entry : monthMap.entrySet()) {
            Map<String, Object> item = new HashMap<>();
            item.put("month", entry.getKey());
            item.put("serialNos", entry.getValue().isEmpty() ? null : new ArrayList<>(entry.getValue())); // Convert Set back to List for response
            response.add(item);
        }

        return response;
    }

    public List<StockReportResponse> getStockReport(String fromDate, String toDate) {
        List<CSOReport> reports = reportRepository.findReportsByDateRange(fromDate, toDate);
        List<FuelStockLog> allLogs = fuelStockLogRepository.findAll();
        List<SalesCalculation> salesCalculations = salesCalculationRepository.findAll();

        Map<String, StockReportResponse> groupedByFuelType = new HashMap<>();

        reports.forEach(report -> {
            String fuelType = Optional.ofNullable(report.getFuelType()).orElse("Unknown");

            StockReportResponse response = groupedByFuelType.getOrDefault(fuelType, new StockReportResponse());

            // Handle potential null values safely
            double openingStock = Optional.ofNullable(report.getOpeningStock()).orElse(0.0);
            double receipt = Optional.ofNullable(report.getReceipt()).orElse(0.0);
            double total = openingStock + receipt;

            double saleStock = salesCalculations.stream()
                    .filter(s -> Objects.equals(s.getTankNumber(), report.getSerialNo()))
                    .map(s -> Optional.ofNullable(s.getCumulativeSales()).orElse(0.0))
                    .findFirst()
                    .orElse(0.0);

            double balance = total - saleStock;

            response.setFuelType(fuelType);
            response.setOpeningStock(response.getOpeningStock() != null ? response.getOpeningStock() + openingStock : openingStock);
            response.setReceipt(response.getReceipt() != null ? response.getReceipt() + receipt : receipt);
            response.setSaleStock(response.getSaleStock() != null ? response.getSaleStock() + saleStock : saleStock);
            response.setTotal(response.getTotal() != null ? response.getTotal() + total : total);
            response.setBalance(response.getBalance() != null ? response.getBalance() + balance : balance);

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
        response.setSerialNumber(base.getSerialNo());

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
