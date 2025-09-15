package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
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
import org.apache.commons.collections4.CollectionUtils;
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
import java.time.format.DateTimeParseException;
import java.time.format.TextStyle;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportServiceImpl implements ReportService {

    private final FuelStockLogRepository fuelStockLogRepository;
    private final FuelStockRepository fuelStockRepository;
    private  final SalesCalculationRepository salesCalculationRepository;
    private final ReportRepository reportRepository;
    private final ReportPetrolPumpRepository reportPetrolPumpRepository;
    private final PurchaseRepository purchaseRepository;
    private final ExpenseRepository expenseRepository;
    private final FuelSaleRepository fuelSaleRepository;
    private final NozzleReadingRepository nozzleReadingRepository;
    private final NonFuelSaleRepository nonFuelSaleRepository;

//    public List<Map<String, Object>> getMonthList(Integer petrolPumpId) {
//        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy"); // Fix: Correct date format
//        Map<String, Set<String>> monthMap = new LinkedHashMap<>(); // Changed to Set for uniqueness
//
//        // Initialize month map
//        for (Month month : Month.values()) {
//            monthMap.put(month.getDisplayName(TextStyle.FULL, Locale.ENGLISH), new LinkedHashSet<>()); // Ensures unique serial numbers
//        }
//
//        List<CSOReport> reports = reportRepository.findByPetrolPumpId(petrolPumpId);
//        for (CSOReport report : reports) {
//            try {
//                String reportDateStr = report.getFromDate();
//                if (reportDateStr != null && !reportDateStr.trim().isEmpty()) { // Added null check
//                    LocalDate fromDate = LocalDate.parse(reportDateStr, formatter);
//                    String monthName = fromDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
//
//                    // Debugging
//                    System.err.println("Parsed Date: " + reportDateStr + ", Month: " + monthName);
//
//                    monthMap.get(monthName).add(report.getSerialNo()); // Ensures unique values
//                } else {
//                    System.err.println("Invalid or empty date: " + reportDateStr);
//                }
//            } catch (Exception e) {
//                System.err.println("Error parsing date: " + report.getFromDate() + " - " + e.getMessage());
//            }
//        }
//
//        // Convert to response format
//        List<Map<String, Object>> response = new ArrayList<>();
//        for (Map.Entry<String, Set<String>> entry : monthMap.entrySet()) {
//            Map<String, Object> item = new HashMap<>();
//            item.put("month", entry.getKey());
//            item.put("serialNos", entry.getValue().isEmpty() ? null : new ArrayList<>(entry.getValue())); // Convert Set back to List for response
//            response.add(item);
//        }
//
//        return response;
//    }


    @Override
    public List<Map<String, Object>> getMonthList(Integer petrolPumpId) {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        Map<String, Map<String, String>> monthMap = new LinkedHashMap<>();

        // Initialize month map with null FirstHalf and SecondHalf
        for (Month month : Month.values()) {
            Map<String, String> halves = new HashMap<>();
            halves.put("firstHalf", null);
            halves.put("secondHalf", null);
            monthMap.put(month.getDisplayName(TextStyle.FULL, Locale.ENGLISH), halves);
        }

        List<CSOReport> reports = reportRepository.findByPetrolPumpId(petrolPumpId);
        for (CSOReport report : reports) {
            try {
                String reportDateStr = report.getFromDate();
                if (reportDateStr != null && !reportDateStr.trim().isEmpty()) {
                    LocalDate fromDate = LocalDate.parse(reportDateStr, formatter);
                    String monthName = fromDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);

                    int dayOfMonth = fromDate.getDayOfMonth();
                    String half = (dayOfMonth <= 15) ? "firstHalf" : "secondHalf";

                    // Put serialNo into respective half
                    monthMap.get(monthName).put(half, report.getSerialNo());

                } else {
                    System.err.println("Invalid or empty date: " + reportDateStr);
                }
            } catch (Exception e) {
                System.err.println("Error parsing date: " + report.getFromDate() + " - " + e.getMessage());
            }
        }

        // Convert to response format
        List<Map<String, Object>> response = new ArrayList<>();
        for (Map.Entry<String, Map<String, String>> entry : monthMap.entrySet()) {
            Map<String, Object> item = new HashMap<>();
            item.put("month", entry.getKey());

            Map<String, String> halves = entry.getValue();
            if (halves.get("firstHalf") == null && halves.get("secondHalf") == null) {
                item.put("serialNos", null);
            } else {
                item.put("serialNos", halves);
            }
            response.add(item);
        }

        return response;
    }


//    @Override
//    public List<StockReportResponse> getStockReport(String fromDate, String toDate, Integer petrolPumpId) {
//        List<CSOReport> reports = reportRepository.findReportsByDateRange(fromDate, toDate, petrolPumpId);
//        List<FuelStockLog> allLogs = fuelStockLogRepository.findAll();
//        List<SalesCalculation> salesCalculations = salesCalculationRepository.findByPetrolPumpId(petrolPumpId);
//
//        Map<String, StockReportResponse> groupedByFuelType = new HashMap<>();
//
//        reports.forEach(report -> {
//            String fuelType = Optional.ofNullable(report.getFuelType()).orElse("Unknown");
//
//            StockReportResponse response = groupedByFuelType.getOrDefault(fuelType, new StockReportResponse());
//
//            // Handle potential null values safely
//            double openingStock = Optional.ofNullable(report.getOpeningStock()).orElse(0.0);
//            double receipt = Optional.ofNullable(report.getReceipt()).orElse(0.0);
//            double total = openingStock + receipt;
//
//            double saleStock = salesCalculations.stream()
//                    .filter(s -> Objects.equals(s.getTankNumber(), report.getSerialNo()))
//                    .map(s -> Optional.ofNullable(s.getCumulativeSales()).orElse(0.0))
//                    .findFirst()
//                    .orElse(0.0);
//
//            double balance = total - saleStock;
//
//            response.setFuelType(fuelType);
//            response.setOpeningStock(response.getOpeningStock() != null ? response.getOpeningStock() + openingStock : openingStock);
//            response.setReceipt(response.getReceipt() != null ? response.getReceipt() + receipt : receipt);
//            response.setSaleStock(response.getSaleStock() != null ? response.getSaleStock() + saleStock : saleStock);
//            response.setTotal(response.getTotal() != null ? response.getTotal() + total : total);
//            response.setBalance(response.getBalance() != null ? response.getBalance() + balance : balance);
//
//            groupedByFuelType.put(fuelType, response);
//        });
//
//        List<String> fuelTypesToMultiply = Arrays.asList("MS", "HSD", "XP 95", "XG");
//        fuelTypesToMultiply.forEach(fuelType -> {
//            if (groupedByFuelType.containsKey(fuelType)) {
//                StockReportResponse response = groupedByFuelType.get(fuelType);
//                response.setOpeningStock(response.getOpeningStock() * 15);
//                response.setReceipt(response.getReceipt() * 15);
//                response.setTotal(response.getTotal() * 15);
//                response.setSaleStock(response.getSaleStock() * 15);
//                response.setBalance(response.getBalance() * 15);
//            }
//        });
//
//        return new ArrayList<>(groupedByFuelType.values());
//    }

    @Override
    public Map<String, Object> getStockReport(String fromDate, String toDate, Integer petrolPumpId) {
        List<Object[]> results = fuelStockRepository
                .findStockReportByPetrolPumpIdAndDateRange(petrolPumpId, fromDate, toDate);

        List<StockReportResponse> reportList = new ArrayList<>();
        for (Object[] row : results) {
            String fuelType = row[0] != null ? row[0].toString() : "Unknown";
            Double openingStock = row[1] != null ? ((Number) row[1]).doubleValue() : 0.0;
            Double receipt = row[2] != null ? ((Number) row[2]).doubleValue() : 0.0;
            Double saleStock = row[3] != null ? ((Number) row[3]).doubleValue() : 0.0;
            double total = openingStock + receipt;
            StockReportResponse stockReportResponse = new StockReportResponse(fuelType, openingStock, receipt, total, saleStock);
            reportList.add(stockReportResponse);
        }
        return Map.of(EfuelConstants.MESSAGE, "All required data fetched successfully",
                "cso_report_required_data",reportList, EfuelConstants.STATUS, EfuelConstants.SUCCESS);
    }



    @Override
    public String createReport(CSOReportInput requestInput) {
        try {
            // ✅ Validate input
            if (requestInput == null
                    || requestInput.getFromDate() == null || requestInput.getFromDate().isBlank()
                    || requestInput.getToDate() == null || requestInput.getToDate().isBlank()
                    || requestInput.getSerialNumber() == null || requestInput.getSerialNumber().isBlank()
                    || requestInput.getCsoReportDetails() == null || requestInput.getCsoReportDetails().isEmpty()
                    || requestInput.getPetrolPumpId() == null) {
                return "Invalid input data";
            }

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            LocalDate fromDate = LocalDate.parse(requestInput.getFromDate(), formatter);
            LocalDate toDate = LocalDate.parse(requestInput.getToDate(), formatter);

            // ✅ Rule 1: fromDate and toDate should not be same
            if (fromDate.isEqual(toDate)) {
                return "From and To date cannot be the same";
            }

            // ✅ Rule 2: Max allowed range is 15 days
            long daysBetween = ChronoUnit.DAYS.between(fromDate, toDate);
            if (daysBetween >= 15) {
                return "Date range cannot exceed 15 days";
            }

            // ✅ Rule 3: Must be in same month & year
            if (fromDate.getMonthValue() != toDate.getMonthValue() ||
                    fromDate.getYear() != toDate.getYear()) {
                return "From and To dates must be in the same month and year";
            }

            int startDay = fromDate.getDayOfMonth();
            int endDay = toDate.getDayOfMonth();

            boolean isFirstHalf = (startDay >= 1 && endDay <= 15);
            boolean isSecondHalf = (startDay >= 16 && endDay <= fromDate.lengthOfMonth());

            if (!(isFirstHalf || isSecondHalf)) {
                return "Date range must be within either 1st–15th or 16th–end of the month";
            }

            // ✅ Check if report already uploaded for this half
            List<CSOReport> existingReports = reportRepository.findByPetrolPumpIdAndMonthAndYear(
                    requestInput.getPetrolPumpId(), fromDate.getMonthValue(), fromDate.getYear());

            boolean alreadyUploadedThisHalf = existingReports.stream().anyMatch(r -> {
                LocalDate existingFrom = LocalDate.parse(r.getFromDate(), formatter);
                LocalDate existingTo = LocalDate.parse(r.getToDate(), formatter);

                boolean existingFirstHalf = (existingFrom.getDayOfMonth() >= 1 && existingTo.getDayOfMonth() <= 15);
                boolean existingSecondHalf = (existingFrom.getDayOfMonth() >= 16 && existingTo.getDayOfMonth() <= existingFrom.lengthOfMonth());

                return (isFirstHalf && existingFirstHalf) || (isSecondHalf && existingSecondHalf);
            });

            if (alreadyUploadedThisHalf) {
                return "CSO report already submitted for this half of the month";
            }

            // ✅ Save reports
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
                report.setPetrolPumpId(requestInput.getPetrolPumpId());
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

        } catch (DateTimeParseException e) {
            return "Invalid date format. Expected format is dd/MM/yyyy";
        } catch (RuntimeException e) {
            return e.getMessage();
        } catch (Exception e) {
            return "Unexpected error occurred. Please try again later."+e.getMessage();
        }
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

    @Override
    public boolean generateGSTExcelReport(Integer petrolPumpId, String startDate, String endDate, HttpServletResponse response) throws IOException {

        Workbook workbook = new XSSFWorkbook();

        boolean hasData = false;

        hasData |= addPurchaseSheet(workbook, petrolPumpId, startDate, endDate);
        hasData |= addDGExpenseSheet(workbook, petrolPumpId, startDate, endDate);
        hasData |= addFuelSaleSheet(workbook, petrolPumpId, startDate, endDate);
        hasData |= addNonFuelSaleSheet(workbook, petrolPumpId, startDate, endDate);

        if (!hasData) {
            workbook.close();
            return false; // No data found
        }

        response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        response.setHeader("Content-Disposition", "attachment; filename=report.xlsx");
        workbook.write(response.getOutputStream());
        workbook.close();
        return true;
    }

    private boolean addPurchaseSheet(Workbook workbook, Integer pumpId, String start, String end) {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        LocalDate startDate = LocalDate.parse(start, formatter);
        LocalDate endDate = LocalDate.parse(end, formatter).plusDays(1); // inclusive
        LocalDateTime startDateTime = startDate.atStartOfDay();
        LocalDateTime endDateTime = endDate.atStartOfDay();

        List<PurchaseDetails> purchases = purchaseRepository.findAllByPumpIdAndDateRange(pumpId, startDateTime, endDateTime);

        if (CollectionUtils.isEmpty(purchases)) {
            return false;
        }

        // MS HSD Purchase Sheet
        Sheet fuelSheet = workbook.createSheet("MS HSD Purchase");
        Row fuelHeader = fuelSheet.createRow(0);
        String[] fuelCols = {"Invoice No", "Invoice Date", "Vendor", "Fuel Type", "Litres", "Base Value", "VAT", "TCS", "Amount"};
        for (int i = 0; i < fuelCols.length; i++) {
            fuelHeader.createCell(i).setCellValue(fuelCols[i]);
        }

        int fuelRowNum = 1;
        for (PurchaseDetails pd : purchases) {
            if (pd.getFuelDetails() != null) {
                for (PurchaseFuelType fuel : pd.getFuelDetails()) {
                    Row row = fuelSheet.createRow(fuelRowNum++);
                    row.createCell(0).setCellValue(safeString(pd.getInvoiceNo()));
                    row.createCell(1).setCellValue(safeString(pd.getInvoiceDate()));
                    row.createCell(2).setCellValue(safeString(pd.getVendorName()));
                    row.createCell(3).setCellValue(safeString(fuel.getFuelType()));
                    row.createCell(4).setCellValue(safeDouble(fuel.getLitres()));
                    row.createCell(5).setCellValue(safeDouble(fuel.getBaseValue()));
                    row.createCell(6).setCellValue(safeDouble(fuel.getVat()));
                    row.createCell(7).setCellValue(safeDouble(fuel.getTcs()));
                    row.createCell(8).setCellValue(safeDouble(fuel.getAmount()));
                }
            }
        }

        // Lubricant Purchase Sheet
        Sheet lubeSheet = workbook.createSheet("Lubricant Purchase");
        Row lubeHeader = lubeSheet.createRow(0);
        String[] lubeCols = {"Date","Invoice No", "Gross Amount", "Schema Discount", "Taxable Amount", "Cgst", "Sgst", "Net Total", "Round Off", "Invoice Amount"};
        for (int i = 0; i < lubeCols.length; i++) {
            lubeHeader.createCell(i).setCellValue(lubeCols[i]);
        }

        List<PurchaseDetails> LubPurchases = purchaseRepository.findAllLubPurchaseByPumpIdAndDateRange(pumpId, startDateTime, endDateTime);
        int lubeRowNum = 1;
        for (PurchaseDetails pd : LubPurchases) {
            if (pd.getProductDetails() != null) {
                        Row row = lubeSheet.createRow(lubeRowNum++);
                        row.createCell(0).setCellValue(safeString(pd.getInvoiceDate()));
                        row.createCell(1).setCellValue(safeString(pd.getInvoiceNo()));
                        row.createCell(2).setCellValue(safeDouble(pd.getGrossAmount()));
                        row.createCell(3).setCellValue(safeDouble(pd.getSchemaDiscount()));
                        row.createCell(4).setCellValue(safeDouble(pd.getTaxableAmount()));
                        row.createCell(5).setCellValue(safeDouble(pd.getCgst()));
                        row.createCell(6).setCellValue(safeDouble(pd.getSgst()));
                        row.createCell(7).setCellValue(safeDouble(pd.getNetTotal()));
                        row.createCell(8).setCellValue(safeDouble(pd.getRoundOff()));
                        row.createCell(9).setCellValue(safeDouble(pd.getInvoiceAmount()));
            }
        }

        return true;
    }


    private boolean addDGExpenseSheet(Workbook workbook, Integer pumpId, String start, String end) {
        List<ExpenseDetails> data = expenseRepository.findDGExpenseByPumpAndDate(pumpId, start, end);
        if (CollectionUtils.isEmpty(data) ){
            return false;
        }
        System.out.println("Dg Fuel: "+data.size());
        Sheet sheet = workbook.createSheet("DG Fuel Expense");
        Row header = sheet.createRow(0);
        header.createCell(0).setCellValue("Date");
        header.createCell(1).setCellValue("Volume");
        header.createCell(2).setCellValue("Unit price");
        header.createCell(3).setCellValue("Amount");


        int i = 1;
        for (ExpenseDetails d : data) {
            Row row = sheet.createRow(i++);
            row.createCell(0).setCellValue(d.getExpenseDate() != null ? d.getExpenseDate() : "");
            row.createCell(1).setCellValue(safeDouble(d.getVolume()));
            row.createCell(2).setCellValue(safeDouble(d.getTotalAmount()/d.getVolume()));
            row.createCell(3).setCellValue(safeDouble(d.getTotalAmount()));
        }
        return true;
    }

    private boolean addFuelSaleSheet(Workbook workbook, Integer pumpId, String start, String end) {

        List<FuelSale> fuelSales = fuelSaleRepository.findFuelSalesWithNozzleByPumpAndDate(pumpId, start, end);
        if (CollectionUtils.isEmpty(fuelSales)){
            return false;
        }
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
        return true;
    }

    private boolean addNonFuelSaleSheet(Workbook workbook, Integer pumpId, String start, String end) {
        List<NonFuelSale> data = nonFuelSaleRepository.findByPumpAndSoldDateRange(pumpId, start, end);

        if (CollectionUtils.isEmpty(data)){
            return false;
        }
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
        return true;
    }

    private double safeDouble(Double value) {
        return value != null ? value : 0.0;
    }

    private String safeString(String value) {
        return value != null ? value : "";
    }

}
