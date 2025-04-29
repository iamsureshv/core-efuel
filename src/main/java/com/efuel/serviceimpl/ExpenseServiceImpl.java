package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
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
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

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
    private final UserRepository userRepository;

    @Override
    public void saveDGFuelling(DGFuelingInput dgFuellingInput, MultipartFile receiptImage, MultipartFile fillingVideo) {
        try {
            ExpenseDetails expensesDetails = new ExpenseDetails();
            expensesDetails.setVolume(dgFuellingInput.getLitre());
            expensesDetails.setUserId(dgFuellingInput.getUserId());
            expensesDetails.setPetrolPumpId(dgFuellingInput.getPetrolPumpId());
            expensesDetails.setTotalAmount(dgFuellingInput.getTotalAmount());
            expensesDetails.setExpenseType(EfuelConstants.DG_FUEL);
            expensesDetails.setStatus(EfuelConstants.APPROVED_PENDING);
            expensesDetails.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
            expensesDetails.setCreatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
             if (receiptImage != null && !receiptImage.isEmpty()) {
                List<MultipartFile> imageFiles = Collections.singletonList(receiptImage);
                MultipleImageResponse receiptUploadResponse = uploadImageHelper.uploadImages(imageFiles);
                if (receiptUploadResponse.getStatus().equals(EfuelConstants.SUCCESS)) {
                    expensesDetails.setDgFuelReceipt(receiptUploadResponse.getFileNames().get(0));
                }
            }
            if (fillingVideo != null && !fillingVideo.isEmpty()) {
                String uploadedVideoName = uploadImageHelper.uploadVideo(fillingVideo);
                expensesDetails.setDgFuelVideo(uploadedVideoName);
            }

            expenseRepository.save(expensesDetails);
        } catch (Exception e) {
            throw new RuntimeException("Error while saving DG fueling data: " + e.getMessage());
        }
    }

    public List<MonthlyDGFuelingResponse> getAllDGFuelings() {
        List<ExpenseDetails> expenseDetailsList = expenseRepository.findAllDGFuelExpenses();

        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        Map<String, List<DGFuelingResponse>> groupedByMonth = expenseDetailsList.stream()
                .map(expenseDetails -> {
                    LocalDateTime createdDateTime = expenseDetails.getCreatedTime(); // actual createdTime from entity
                    String formattedDate = createdDateTime.format(dateFormatter);   // format to "dd-MM-yyyy"

                    String createdBy;
                    if (expenseDetails.getUserId() == null) {
                        createdBy = "User ID is null for expense with ID: " + expenseDetails.getId();
                    } else {
                        User user = userRepository.findById(expenseDetails.getUserId())
                                .orElseThrow(() -> new RuntimeException("User not found for ID: " + expenseDetails.getUserId()));
                        createdBy = user.getFullName();
                    }

                    return new DGFuelingResponse(formattedDate, expenseDetails.getId(), createdBy);
                })
                .collect(Collectors.groupingBy(response -> {
                    LocalDate date = LocalDate.parse(response.getCreatedDate(), dateFormatter); // parse back for grouping
                    String monthName = date.getMonth().name();
                    monthName = monthName.substring(0, 1) + monthName.substring(1).toLowerCase(); // e.g. April
                    return monthName + "-" + date.getYear(); // e.g. April-2025
                }));

        return groupedByMonth.entrySet().stream()
                .map(entry -> new MonthlyDGFuelingResponse(entry.getKey(), entry.getValue()))
                .collect(Collectors.toList());
    }


    @Override
    public void saveOtherExpenses(AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) {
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
            try {
                MultipleImageResponse uploadResponse = uploadImageHelper.uploadImages(billImage);
                String fileNamesCommaSeparated = String.join(",", uploadResponse.getFileNames());
                expenseDetails.setBillImage(fileNamesCommaSeparated);
            } catch (Exception e) {
                log.error("Error uploading the bill image: " + e.getMessage());
                throw new RuntimeException("Failed to upload the bill image");
            }
        }

        expenseRepository.save(expenseDetails);
    }

    @Override
    public List<MonthlyOtherExpenseResponse> getOtherExpenseList() {
        List<ExpenseDetails> allExpenses = expenseRepository.findAllOtherExpense();

        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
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
                            exp.getId(),
                            formattedDate
                    );
                })
                .collect(Collectors.groupingBy(resp -> {
                    try {
                        LocalDate date = LocalDate.parse(resp.getExpenseDate(), outputFormatter);
                        String monthName = date.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH); // e.g., April
                        return monthName + " " + date.getYear();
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
            return null;
        }

        ExpenseDetails expense = optional.get();

        return new MediaExpenseResponse(
                expense.getDgFuelReceipt(),
                expense.getDgFuelVideo(),
                expense.getVolume(),
                expense.getTotalAmount(),
                expense.getId()
        );
    }

}
