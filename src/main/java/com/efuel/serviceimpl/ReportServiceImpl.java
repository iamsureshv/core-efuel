package com.efuel.serviceimpl;

import com.efuel.input.CSOReportDetailsInput;
import com.efuel.input.CSOReportInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.CSODetailResponse;
import com.efuel.response.CSOReportResponse;
import com.efuel.response.StockReportResponse;
import com.efuel.service.ReportService;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.IOException;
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
    private final PurchaseRepository purchaseRepository;
    private final ExpenseRepository expenseRepository;
    private final FuelSaleRepository fuelSaleRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;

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

    @Override
    public void generateGSTExcelReport(Integer petrolPumpId, String startDate, String endDate, HttpServletResponse response) throws IOException {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        DateTimeFormatter formatter2 = DateTimeFormatter.ofPattern("yyyy-MM-dd");

        LocalDate start = LocalDate.parse(startDate, formatter);
        LocalDate end = LocalDate.parse(endDate, formatter);

        Workbook workbook = new XSSFWorkbook();

        addPurchaseSheet(workbook, petrolPumpId, start, end);
        addDGExpenseSheet(workbook, petrolPumpId, startDate, endDate);
        addFuelSaleSheet(workbook, petrolPumpId, startDate, endDate);
        addNonFuelSaleSheet(workbook, petrolPumpId, startDate, endDate);

        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader("Content-Disposition", "attachment; filename=report.xlsx");
        workbook.write(response.getOutputStream());
        workbook.close();
    }

    private void addPurchaseSheet(Workbook workbook, Integer pumpId, LocalDate start, LocalDate end) {
        List<PurchaseDetails> data = purchaseRepository.findByPumpAndDateRange(pumpId, start, end);
        System.out.println("Purchase: "+data.size());
        Sheet sheet = workbook.createSheet("Purchase");

        Row header = sheet.createRow(0);
        header.createCell(0).setCellValue("Invoice No");
        header.createCell(1).setCellValue("Vendor");
        header.createCell(2).setCellValue("Invoice Date");
        header.createCell(3).setCellValue("Gross");
        header.createCell(4).setCellValue("CGST");
        header.createCell(5).setCellValue("SGST");
        header.createCell(6).setCellValue("Total");

        int i = 1;
        for (PurchaseDetails p : data) {
            Row row = sheet.createRow(i++);
            row.createCell(0).setCellValue(safeString(p.getInvoiceNo()));
            row.createCell(1).setCellValue(safeString(p.getVendorName()));
            row.createCell(2).setCellValue(p.getInvoiceDate() != null ? p.getInvoiceDate().toString() : "");
            row.createCell(3).setCellValue(safeDouble(p.getGrossAmount()));
            row.createCell(4).setCellValue(safeDouble(p.getCgst()));
            row.createCell(5).setCellValue(safeDouble(p.getSgst()));
            row.createCell(6).setCellValue(safeDouble(p.getInvoiceAmount()));
        }
    }


    private void addDGExpenseSheet(Workbook workbook, Integer pumpId, String start, String end) {
        List<ExpenseDetails> data = expenseRepository.findDGExpenseByPumpAndDate(pumpId, start, end);
        System.out.println("Dg Fuel: "+data.size());
        Sheet sheet = workbook.createSheet("DG Fuel Expense");
        Row header = sheet.createRow(0);
        header.createCell(0).setCellValue("Date");
        header.createCell(1).setCellValue("Volume");
        header.createCell(2).setCellValue("Amount");
        header.createCell(3).setCellValue("Title");

        int i = 1;
        for (ExpenseDetails d : data) {
            Row row = sheet.createRow(i++);
            row.createCell(0).setCellValue(d.getExpenseDate() != null ? d.getExpenseDate() : "");
            row.createCell(1).setCellValue(safeDouble(d.getVolume()));
            row.createCell(2).setCellValue(safeDouble(d.getTotalAmount()));
            row.createCell(3).setCellValue(safeString(d.getTitle()));
        }
    }

    private void addFuelSaleSheet(Workbook workbook, Integer pumpId, String start, String end) {
        List<FuelSale> fuelSales = fuelSaleRepository.findFuelSalesWithNozzleByPumpAndDate(pumpId, start, end);
        System.out.println("Fuel sale: "+fuelSales.size());
        Sheet sheet = workbook.createSheet("Fuel Sale & Nozzle");
        Row header = sheet.createRow(0);
        header.createCell(0).setCellValue("Date");
        header.createCell(1).setCellValue("Dispensing Unit");
        header.createCell(2).setCellValue("Opening Reading");
        header.createCell(3).setCellValue("Closing Reading");
        header.createCell(4).setCellValue("Volume");
        header.createCell(5).setCellValue("Amount");

        int rowIndex = 1;
        for (FuelSale f : fuelSales) {
            List<NozzleReading> readings = nozzleReadingRepository.findByFuelSaleId(f.getId());
            for (NozzleReading r : readings) {
                Row row = sheet.createRow(rowIndex++);
                row.createCell(0).setCellValue(safeString(f.getDate()));
                row.createCell(1).setCellValue(safeString(f.getDispensingUnit()));
                row.createCell(2).setCellValue(safeDouble(r.getOpeningReading()));
                row.createCell(3).setCellValue(safeDouble(r.getClosingReading()));
                row.createCell(4).setCellValue(safeDouble(r.getSaleVolume()));
                row.createCell(5).setCellValue(safeDouble(r.getSaleAmount()));
            }
        }
    }

    private void addNonFuelSaleSheet(Workbook workbook, Integer pumpId, String start, String end) {
        List<NonFuelSale> data = nonFuelSaleRepository.findByPumpAndSoldDateRange(pumpId, start, end);
        System.out.println("Non fuel sale: "+data.size());
        Sheet sheet = workbook.createSheet("Non-Fuel Sale");
        Row header = sheet.createRow(0);
        header.createCell(0).setCellValue("Date");
        header.createCell(1).setCellValue("Category");
        header.createCell(2).setCellValue("Type");
        header.createCell(3).setCellValue("Product");
        header.createCell(4).setCellValue("Qty");
        header.createCell(5).setCellValue("Payment");
        header.createCell(6).setCellValue("Total");

        int i = 1;
        for (NonFuelSale s : data) {
            Row row = sheet.createRow(i++);
            row.createCell(0).setCellValue(safeString(s.getSoldDate()));
            row.createCell(1).setCellValue(safeString(s.getProductCategory()));
            row.createCell(2).setCellValue(safeString(s.getProductType()));
            row.createCell(3).setCellValue(safeString(s.getProductName()));
            row.createCell(4).setCellValue(safeDouble(s.getUomQty()));
            row.createCell(5).setCellValue(safeString(s.getPaymentType()));
            row.createCell(6).setCellValue(safeDouble(s.getTotal()));
        }
    }

    private double safeDouble(Double value) {
        return value != null ? value : 0.0;
    }

    private String safeString(String value) {
        return value != null ? value : "";
    }

}
