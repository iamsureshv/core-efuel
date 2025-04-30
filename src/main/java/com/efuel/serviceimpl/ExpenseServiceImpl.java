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
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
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
    private String imagePath;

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
            if (receiptImage != null && !receiptImage.isEmpty()) {
                List<MultipartFile> imageFiles = Collections.singletonList(receiptImage);
                MultipleImageResponse receiptUploadResponse = uploadImageHelper.uploadImages(imageFiles);
                if (receiptUploadResponse.getStatus().equals(EfuelConstants.SUCCESS)) {
                    String uploadedImageName = receiptUploadResponse.getFileNames().get(0);
                    expenseDetails.setDgFuelReceipt(uploadedImageName);
                } else {
                    throw new RuntimeException("Failed to upload receipt image");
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

                    return new DGFuelingResponse(formattedDate, expenseDetails.getId(), createdBy,expenseDetails.getStatus());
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

            if (EfuelConstants.SUCCESS.equals(receiptUploadResponse.getStatus()) &&
                    !receiptUploadResponse.getFileNames().isEmpty()) {

                String uploadedImageName = receiptUploadResponse.getFileNames().get(0);
                expenseDetails.setBillImage(uploadedImageName);

            } else {
                throw new RuntimeException("Failed to upload bill image");
            }
        }

//        if (billImage != null && !billImage.isEmpty()) {
//            try {
//                MultipleImageResponse uploadResponse = uploadImageHelper.uploadImages(billImage);
//                String fileNamesCommaSeparated = String.join(",", uploadResponse.getFileNames());
//                expenseDetails.setBillImage(fileNamesCommaSeparated);
//            } catch (Exception e) {
//                log.error("Error uploading the bill image: " + e.getMessage());
//                throw new RuntimeException("Failed to upload the bill image");
//            }
//        }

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

    @Override
    public MediaExpenseResponse getMediaExpense(Integer expenseId, Integer petrolPumpId) {
        Optional<ExpenseDetails> optional = expenseRepository.findByIdAndPetrolPumpId(expenseId, petrolPumpId);

        if (optional.isEmpty()) {
            throw new ResourceNotFoundException("Expense not found for given ID and Petrol Pump ID");
        }

        ExpenseDetails expense = optional.get();

        String base64Receipt = null;
        String base64Video = null;

        if (expense.getDgFuelReceipt() != null) {
            String receiptPath = Paths.get(imagePath, expense.getDgFuelReceipt()).toString();
            base64Receipt = retrieveImageHelper.encodeFileToBase64WithStreaming(receiptPath);
        }

//        if (expense.getDgFuelVideo() != null) {
//            String videoPath = Paths.get(imagePath, expense.getDgFuelVideo()).toString();
//            base64Video = retrieveImageHelper.encodeFileToBase64WithStreaming(videoPath); // reuse the same streaming method
//        }

        return new MediaExpenseResponse(
                base64Receipt,
//                base64Video,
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
            String receiptPath = Paths.get(imagePath, expense.getBillImage()).toString();
            base64Image = retrieveImageHelper.encodeFileToBase64WithStreaming(receiptPath);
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


}
