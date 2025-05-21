package com.efuel.serviceimpl;

import com.amazonaws.services.applicationdiscovery.model.ResourceNotFoundException;
import com.efuel.constants.EfuelConstants;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.model.ExpenseDetails;
import com.efuel.model.User;
import com.efuel.repository.ExpenseRepository;
import com.efuel.repository.UserRepository;
import com.efuel.response.*;
import com.efuel.service.ExpenseService;
import com.efuel.util.EfuelUtil;
import com.itextpdf.kernel.pdf.PdfDocument;
import com.itextpdf.kernel.pdf.PdfWriter;
import com.itextpdf.layout.Document;
import com.itextpdf.layout.element.Paragraph;
import com.itextpdf.layout.element.Table;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ExpenseServiceImpl implements ExpenseService {
    private final UploadImageHelper uploadImageHelper;
    private final ExpenseRepository expenseRepository;
    private final RetrieveImageHelper retrieveImageHelper;
    private final UserRepository userRepository;

    @Value("${shift.upload.path}")
    private String uploadPath;

    @Override
    public void saveDGFuelling(DGFuelingInput dgFuellingInput, MultipartFile receiptImage, MultipartFile fillingVideo) {
        try {
            ExpenseDetails expenseDetails = new ExpenseDetails();
            expenseDetails.setVolume(dgFuellingInput.getLitre());
            expenseDetails.setUserId(dgFuellingInput.getUserId());
            expenseDetails.setPetrolPumpId(dgFuellingInput.getPetrolPumpId());
            expenseDetails.setTotalAmount(dgFuellingInput.getTotalAmount());
            expenseDetails.setExpenseType(EfuelConstants.DG_FUEL);
            expenseDetails.setStatus(EfuelConstants.APPROVED_PENDING);
            expenseDetails.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
            expenseDetails.setCreatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
           expenseDetails.setExpenseDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());

            if (receiptImage != null && !receiptImage.isEmpty()) {
                MultipleImageResponse response = uploadImageHelper.uploadImages(List.of(receiptImage));
                if (EfuelConstants.SUCCESS.equals(response.getStatus()) && !response.getFileNames().isEmpty()) {
                    String filePath = response.getFileNames().get(0);
                    expenseDetails.setDgFuelReceipt(filePath);
                }
            }
            if (fillingVideo != null && !fillingVideo.isEmpty()) {
                String uploadedVideoName = uploadImageHelper.uploadVideo(fillingVideo);
                expenseDetails.setDgFuelVideo(uploadedVideoName);
            }
            expenseRepository.save(expenseDetails);
        } catch (Exception e) {
            throw new RuntimeException("Error while saving DG fueling data: " + e.getMessage());
        }
    }

    public List<MonthlyDGFuelingResponse> getAllDGFuelings() {
        List<ExpenseDetails> expenseDetailsList = expenseRepository.findAllDGFuelExpenses();

        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        Map<String, List<DGFuelingResponse>> groupedByMonth = expenseDetailsList.stream()
                .map(expenseDetails -> {
                    LocalDateTime createdDateTime = expenseDetails.getCreatedTime();
                    String formattedDate = createdDateTime.format(dateFormatter);

                    String createdBy;
                    if (expenseDetails.getUserId() == null) {
                        createdBy = "User ID is null for expense with ID: " + expenseDetails.getId();
                    } else {
                        User user = userRepository.findById(expenseDetails.getUserId())
                                .orElseThrow(() -> new RuntimeException("User not found for ID: " + expenseDetails.getUserId()));
                        createdBy = user.getFullName();
                    }

                    return new DGFuelingResponse(formattedDate, expenseDetails.getId(), createdBy,expenseDetails.getTotalAmount(),expenseDetails.getStatus());
                })
                .collect(Collectors.groupingBy(response -> {
                    LocalDate date = LocalDate.parse(response.getCreatedDate(), dateFormatter);
                    String monthName = date.getMonth().name();
                    monthName = monthName.substring(0, 1) + monthName.substring(1).toLowerCase(); // e.g. April
                    return monthName + "-" + date.getYear();
                }));

        return groupedByMonth.entrySet().stream()
                .map(entry -> new MonthlyDGFuelingResponse(entry.getKey(), entry.getValue()))
                .collect(Collectors.toList());
    }


    @Override
    public void saveOtherExpenses(AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception {
        ExpenseDetails expenseDetails = new ExpenseDetails();

        expenseDetails.setPetrolPumpId(otherExpensesInput.getPetrolPumpId());
        expenseDetails.setUserId(otherExpensesInput.getUserId());
        expenseDetails.setExpenseDate(otherExpensesInput.getExpenseDate());
        expenseDetails.setTitle(otherExpensesInput.getTitle());
        expenseDetails.setExpenseType(EfuelConstants.OTHERS);
        expenseDetails.setTotalAmount(otherExpensesInput.getAmount());
        expenseDetails.setStatus(EfuelConstants.APPROVED_PENDING);
        expenseDetails.setDescription(otherExpensesInput.getDescription());
        expenseDetails.setCreatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
        expenseDetails.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());

        if (billImage != null && !billImage.isEmpty()) {
            MultipleImageResponse receiptUploadResponse = uploadImageHelper.uploadImages(billImage);

            if (EfuelConstants.SUCCESS.equals(receiptUploadResponse.getStatus()) && !receiptUploadResponse.getFileNames().isEmpty()) {
                String filePath = receiptUploadResponse.getFileNames().get(0);
                expenseDetails.setBillImage(filePath);
            } else {
                throw new RuntimeException("Failed to upload bill image");
            }
        }

        expenseRepository.save(expenseDetails);
    }

    @Override
    public List<MonthlyOtherExpenseResponse> getOtherExpenseList() {
        List<ExpenseDetails> allExpenses = expenseRepository.findAllOtherExpense();

        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        Map<String, List<OtherExpenseResponse>> groupedByMonth = allExpenses.stream()
                .map(exp -> {
                    String expenseDate = exp.getExpenseDate();

                    if (expenseDate == null || expenseDate.isBlank()) {
                        expenseDate = EfuelUtil.changeCurrentTimeToDateFromGmtToIST();
                    }

                    LocalDate parsedDate = LocalDate.parse(expenseDate, inputFormatter);
                    String formattedDate = parsedDate.format(outputFormatter);

                    return new OtherExpenseResponse(
                            exp.getTitle(),
                            exp.getTotalAmount(),
                            exp.getStatus(),
                            exp.getId(),
                            formattedDate
                    );
                })
                .collect(Collectors.groupingBy(resp -> {
                    try {
                        LocalDate date = LocalDate.parse(resp.getExpenseDate(), outputFormatter);
                        String monthName = date.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH); // e.g., April
                        return monthName + "-" + date.getYear();
                    } catch (Exception ex) {
                        return "UNKNOWN";
                    }
                }));

        return groupedByMonth.entrySet().stream()
                .map(entry -> new MonthlyOtherExpenseResponse(entry.getKey(), entry.getValue()))
                .collect(Collectors.toList());
    }

    public MediaExpenseResponse getMediaExpense(Integer expenseId, Integer petrolPumpId) throws Exception {
        Optional<ExpenseDetails> optional = expenseRepository.findByIdAndPetrolPumpId(expenseId, petrolPumpId);

        if (optional.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Expense not found for given ID and Petrol Pump ID");
        }

        ExpenseDetails expense = optional.get();
        String base64Receipt = null;
        String base64Video = null;

        if (expense.getDgFuelReceipt() != null) {
            base64Receipt = retrieveImageHelper.getDecryptedImageAsBase64(expense.getDgFuelReceipt()); // Decrypt the image and convert to Base64
        }

        if (expense.getDgFuelVideo() != null) {
            String videoPath = Paths.get(uploadPath, expense.getDgFuelVideo()).toString();
            base64Video = retrieveImageHelper.encodeFileToBase64WithStreaming(videoPath); // Video as Base64
        }


        return new MediaExpenseResponse(
                base64Receipt,
                base64Video,
                expense.getDgFuelReceipt(),
                expense.getDgFuelVideo(),
                expense.getVolume(),
                expense.getTotalAmount(),
                expense.getId()
        );
    }



    public void deleteExpenseById(Integer expenseId) {
        if (!expenseRepository.existsById(expenseId)) {
            throw new EntityNotFoundException("Expense not found with ID: " + expenseId);
        }
        expenseRepository.deleteById(expenseId);
    }

    @Override
    public void updateDGFuelling(Integer expenseId, DGFuelingInput dgFuellingInput,
                                 MultipartFile receiptImage, MultipartFile fillingVideo) throws Exception {
        ExpenseDetails expenseDetails = expenseRepository.findById(expenseId)
                .orElseThrow(() -> new RuntimeException("Expense not found with ID: " + expenseId));

        expenseDetails.setVolume(dgFuellingInput.getLitre());
        expenseDetails.setUserId(dgFuellingInput.getUserId());
        expenseDetails.setPetrolPumpId(dgFuellingInput.getPetrolPumpId());
        expenseDetails.setTotalAmount(dgFuellingInput.getTotalAmount());
        expenseDetails.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());

        if (receiptImage != null && !receiptImage.isEmpty()) {
            List<MultipartFile> imageFiles = Collections.singletonList(receiptImage);
            MultipleImageResponse receiptUploadResponse = uploadImageHelper.uploadImages(imageFiles);
            if (EfuelConstants.SUCCESS.equals(receiptUploadResponse.getStatus())) {
                expenseDetails.setDgFuelReceipt(receiptUploadResponse.getFileNames().get(0));
            } else {
                throw new RuntimeException("Failed to upload updated receipt image");
            }
        }
        if (fillingVideo != null && !fillingVideo.isEmpty()) {
            String uploadedVideoName = uploadImageHelper.uploadVideo(fillingVideo);
            expenseDetails.setDgFuelVideo(uploadedVideoName);
        }
        expenseRepository.save(expenseDetails);
    }

    @Override
    public ExpenseDetailsResponse getExpenseDetails(Integer expenseId, Integer petrolPumpId) {
        ExpenseDetails expense = expenseRepository.findByIdAndPetrolPumpId(expenseId, petrolPumpId)
                .orElseThrow(() -> new RuntimeException(
                        "Expense not found for ID: " + expenseId + " and Petrol Pump ID: " + petrolPumpId));

        String base64Image = null;

        if (expense.getBillImage() != null) {
            try {

                base64Image = retrieveImageHelper.getDecryptedImageAsBase64(expense.getBillImage());
            } catch (Exception e) {
                throw new RuntimeException("Failed to decrypt and load the image for expense ID: " + expenseId, e);
            }
        }
        return new ExpenseDetailsResponse(
                expense.getId(),
                expense.getTitle(),
                expense.getTotalAmount(),
                expense.getDescription(),
                expense.getExpenseDate(),
                base64Image,
                expense.getBillImage()
        );
    }


    @Override
    public void updateOtherExpenses(Integer expenseId, AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception {
        ExpenseDetails existingExpense = expenseRepository.findById(expenseId)
                .orElseThrow(() -> new RuntimeException("Expense not found for ID: " + expenseId));

        existingExpense.setPetrolPumpId(otherExpensesInput.getPetrolPumpId());
        existingExpense.setUserId(otherExpensesInput.getUserId());
        existingExpense.setExpenseDate(otherExpensesInput.getExpenseDate());
        existingExpense.setTitle(otherExpensesInput.getTitle());
        existingExpense.setExpenseType(EfuelConstants.OTHERS);
        existingExpense.setTotalAmount(otherExpensesInput.getAmount());
        existingExpense.setStatus(EfuelConstants.APPROVED_PENDING);
        existingExpense.setDescription(otherExpensesInput.getDescription());
        existingExpense.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());

        if (billImage != null && !billImage.isEmpty()) {
            MultipleImageResponse receiptUploadResponse = uploadImageHelper.uploadImages(billImage);

            if (EfuelConstants.SUCCESS.equals(receiptUploadResponse.getStatus()) &&
                    !receiptUploadResponse.getFileNames().isEmpty()) {

                String uploadedImageName = receiptUploadResponse.getFileNames().get(0);
                existingExpense.setBillImage(uploadedImageName);
            } else {
                throw new RuntimeException("Failed to upload bill image");
            }
        }

        expenseRepository.save(existingExpense);

    }



    public byte[] exportExpenseDetailsToExcel(Integer petrolPumpId, String startDate, String endDate) {
        if (petrolPumpId == null || petrolPumpId <= 0) {
            throw new IllegalArgumentException("Invalid petrol pump ID");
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

        // Convert to strings again if needed for DB query
        String formattedStart = start.format(formatter);
        String formattedEnd = end.format(formatter);
        List<ExpenseDetailsResponse> expenses = expenseRepository.findExpensesForExcelAndPdfExport(petrolPumpId, startDate, endDate);
        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Expense Details");

            // Header
            Row headerRow = sheet.createRow(0);
            headerRow.createCell(0).setCellValue("Title");
            headerRow.createCell(1).setCellValue("Description");
            headerRow.createCell(2).setCellValue("Amount");
            headerRow.createCell(3).setCellValue("date");

            // Data
            int rowIdx = 1;
            for (ExpenseDetailsResponse expense : expenses) {
                Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(expense.getTitle());
                row.createCell(1).setCellValue(expense.getDescription());
                row.createCell(2).setCellValue(expense.getAmount());
                row.createCell(3).setCellValue(expense.getExpenseDate());
            }
//            workbook.write(out);
            try (ByteArrayOutputStream bos = new ByteArrayOutputStream()) {
                workbook.write(bos);
                return bos.toByteArray();
            } finally {
                workbook.close();
            }
        } catch (IOException e) {
            throw new RuntimeException("Failed to export expense details to Excel", e);
        }
    }


//    @Override
//    public byte[] exportExpenseDetailsToPdf(Integer petrolPumpId, String startDate, String endDate) {
//        List<ExpenseDetailsResponse> expenses = expenseRepository.findExpensesForExcelAndPdfExport(petrolPumpId, startDate, endDate);
//
//        try (ByteArrayOutputStream out = new ByteArrayOutputStream()) {
//            PdfWriter writer = new PdfWriter(out);
//            PdfDocument pdfDoc = new PdfDocument(writer);
//            Document document = new Document(pdfDoc);
//
//            document.add(new Paragraph("Monthly Proof of Expense"));
//            document.add(new Paragraph("From: " + startDate + " To: " + endDate));
//            document.add(new Paragraph("\n"));
//
//            Table table = new Table(4);
//            table.addHeaderCell("Title");
//            table.addHeaderCell("Description");
//            table.addHeaderCell("Amount");
//            table.addHeaderCell("Date");
//
//            for (ExpenseDetailsResponse expense : expenses) {
//                table.addCell(expense.getTitle());
//                table.addCell(expense.getDescription());
//                table.addCell(String.valueOf(expense.getAmount()));
//                table.addCell(expense.getExpenseDate());
//            }
//
//            document.add(table);
//            document.close();
//
//            return out.toByteArray();
//        } catch (IOException e) {
//            throw new RuntimeException("Failed to generate PDF", e);
//        }
//    }



    @Override
    public byte[] exportExpenseDetailsToPdf(Integer petrolPumpId, String startDate, String endDate) {
        List<ExpenseDetailsResponse> expenses = expenseRepository.findExpensesForExcelAndPdfExport(petrolPumpId, startDate, endDate);

        try (ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            PdfWriter writer = new PdfWriter(out);
            PdfDocument pdfDoc = new PdfDocument(writer);
            Document document = new Document(pdfDoc);

            document.add(new Paragraph("Monthly Proof of Expense"));
            document.add(new Paragraph("From: " + startDate + " To: " + endDate));
            document.add(new Paragraph("\n"));

            Table table = new Table(4);
            table.addHeaderCell("Title");
            table.addHeaderCell("Description");
            table.addHeaderCell("Amount");
            table.addHeaderCell("Date");

            for (ExpenseDetailsResponse expense : expenses) {
                // Use null-safe handling
                String title = expense.getTitle() != null ? expense.getTitle() : "";
                String description = expense.getDescription() != null ? expense.getDescription() : "";
                String amount = expense.getAmount() != null ? String.valueOf(expense.getAmount()) : "0.00";
                String date = expense.getExpenseDate() != null ? expense.getExpenseDate() : "";

                table.addCell(title);
                table.addCell(description);
                table.addCell(amount);
                table.addCell(date);
            }

            document.add(table);
            document.close();

            return out.toByteArray();
        } catch (IOException e) {
            throw new RuntimeException("Failed to generate PDF", e);
        }
    }



}
