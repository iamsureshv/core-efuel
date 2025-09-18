package com.efuel.serviceimpl;

import com.amazonaws.services.applicationdiscovery.model.ResourceNotFoundException;
import com.efuel.constants.EfuelConstants;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.ExpenseService;
import com.efuel.service.UserService;
import com.efuel.util.EfuelUtil;
import com.itextpdf.kernel.pdf.PdfDocument;
import com.itextpdf.kernel.pdf.PdfWriter;
import com.itextpdf.layout.Document;
import com.itextpdf.layout.element.Paragraph;
import com.itextpdf.layout.element.Table;
import jakarta.persistence.EntityNotFoundException;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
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
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.TextStyle;
import java.time.temporal.TemporalAccessor;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ExpenseServiceImpl implements ExpenseService {
    private final UploadImageHelper uploadImageHelper;
    private final ExpenseRepository expenseRepository;
    private final AdminApprovalsRepository adminApprovalsRepository;
    private final RetrieveImageHelper retrieveImageHelper;
    private final UserRepository userRepository;
    private final NotificationDetailsRepository notificationDetailsRepository;
    private final UserNoticeMappingRepository userNoticeMappingRepository;
    private final SaleCalculationRepository saleCalculationRepository;
    private final UserService userService;

    @Value("${shift.upload.path}")
    private String uploadPath;

    @Override
    public void saveDGFuelling(DGFuelingInput dgFuellingInput, MultipartFile receiptImage) {
        try {
            Optional<User> optionalUser = userRepository.findById(dgFuellingInput.getUserId());
            if (optionalUser.isEmpty()) {
                throw new RuntimeException("User not found with ID: " + dgFuellingInput.getUserId());
            }

            ExpenseDetails expenseDetails = new ExpenseDetails();
            expenseDetails.setVolume(dgFuellingInput.getLitre());
            expenseDetails.setUserId(dgFuellingInput.getUserId());
            expenseDetails.setPetrolPumpId(dgFuellingInput.getPetrolPumpId());
            expenseDetails.setTotalAmount(dgFuellingInput.getTotalAmount());
            expenseDetails.setIsActive(EfuelConstants.STATUS_ACTIVE);
            expenseDetails.setExpenseType(EfuelConstants.DG_FUEL);

            User user = optionalUser.get();
            Integer roleId = user.getRole().getId();

            if (roleId == 3) {
                expenseDetails.setStatus(EfuelConstants.APPROVED);
            } else {
                expenseDetails.setStatus(EfuelConstants.PENDING);
            }

            expenseDetails.setExpenseDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10));

            if (receiptImage != null && !receiptImage.isEmpty()) {
                MultipleImageResponse response = uploadImageHelper.uploadImages(List.of(receiptImage));
                if (EfuelConstants.SUCCESS.equals(response.getStatus()) && !response.getFileNames().isEmpty()) {
                    String filePath = response.getFileNames().get(0);
                    expenseDetails.setDgFuelReceipt(filePath);
                }
            }

            expenseRepository.save(expenseDetails);

            // ✅ Check approval setting before notifying
            Optional<AdminApprovals> approvalOpt =
                    adminApprovalsRepository.findByPetrolPumpIdAndApproveMandatoryAndIsActiveTrue(
                            dgFuellingInput.getPetrolPumpId(),
                            EfuelConstants.DG_FUELLING
                    );

            if (approvalOpt.isPresent()) {
                notifyAdminOnDGFuelCreatedByManager(user, expenseDetails);
            } else {
                log.info("DG Fueling notification skipped: No active approval found for petrolPumpId={}", dgFuellingInput.getPetrolPumpId());
            }

        } catch (Exception e) {
            throw new RuntimeException("Error while saving DG fueling data: " + e.getMessage(), e);
        }
    }


    public void notifyAdminOnDGFuelCreatedByManager(User manager, ExpenseDetails expenseDetails) {
        if (manager.getRole().getId() == 3) {
            log.info("Admin created DG Fuel entry. No notification sent.");
            return;
        }


        List<User> adminUsers = userRepository.findAdminsByPetrolPumpId(expenseDetails.getPetrolPumpId());
        if (CollectionUtils.isEmpty(adminUsers)) {
            log.warn("No admins found to notify.");
            return;
        }

        NotificationDetails notificationDetails = new NotificationDetails();
        notificationDetails.setTitle("DG Fuel Entry Submitted");
        notificationDetails.setSubject("Manager " + manager.getFullName() + " submitted a DG Fuel expense.");
        notificationDetails.setNotificationType("DG_FUEL_SUBMISSION");
        notificationDetails.setStatus(EfuelConstants.PENDING);
        notificationDetails.setPetrolPumpId(expenseDetails.getPetrolPumpId());
        notificationDetailsRepository.save(notificationDetails);

        List<String> deviceTokens = adminUsers.stream()
                .map(User::getDeviceId)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());

        if (deviceTokens.isEmpty()) {
            log.warn("No admin device tokens found for DG Fuel notification.");
            return;
        }

        NotificationRequestNew notification = new NotificationRequestNew();
        notification.setTitle("DG Fuel Expense Submitted");
        notification.setBody(manager.getFullName() + " has submitted a DG fuel request.");
        notification.setDeviceTokens(deviceTokens);
        notification.setData(Map.of(
                "type", "DG_FUEL",
                "status", EfuelConstants.PENDING,
                "action","DGFuelCreatedByManager",
                "expenseId", String.valueOf(expenseDetails.getId()),
                "notificationId", String.valueOf(notificationDetails.getId())
        ));

        String result = PushNotificationService.sendNotificationToMultipleDevices(notification);
        log.info("DG Fuel Notification sent to admins: {}", result);

        List<UserNoticeMapping> mappings = new ArrayList<>();
        for (User admin : adminUsers) {
            UserNoticeMapping mapping = new UserNoticeMapping();
            mapping.setReceiverId(admin.getId());
            mapping.setSenderId(manager.getId());
            mapping.setNotificationId(notificationDetails.getId());
            mapping.setIsRead(false);
            mappings.add(mapping);
        }
        userNoticeMappingRepository.saveAll(mappings);
    }


//    public List<MonthlyDGFuelingResponse> getAllDGFuelings(Integer petrolPumpId) {
//        try {
//            List<Object[]> result = expenseRepository.findGroupedDGFuelExpensesByPetrolPumpId(petrolPumpId);
//            System.out.println("Total records fetched: " + result.size());
//
//            Map<String, List<DGFuelingResponse>> groupedByMonth = result.stream()
//                    .map(row -> {
//                        String monthYear = row[0] != null ? row[0].toString() : "Unknown-Month"; // Ensure no null keys
//                        return new DGFuelingResponse(
//                                monthYear,
//                                Integer.parseInt(row[1].toString()),
//                                userRepository.findById(Integer.parseInt(row[2].toString()))
//                                        .map(User::getFullName)
//                                        .orElse("User Not Found"),
//                                row[3] != null ? Double.parseDouble(row[3].toString()) : null,
//                                Double.parseDouble(row[4].toString()),
//                                row[5].toString()
//                        );
//                    })
//                    .collect(Collectors.groupingBy(DGFuelingResponse::getCreatedDate)); // Ensure safe grouping
//
//
//            List<MonthlyDGFuelingResponse> finalResponse = groupedByMonth.entrySet().stream()
//                    .filter(entry -> entry.getKey() != null && !entry.getKey().equals("Unknown-Month")) // Remove invalid entries
//                    .map(entry -> new MonthlyDGFuelingResponse(entry.getKey(), entry.getValue()))
//                    .collect(Collectors.toList());
//
//
//            return finalResponse;
//
//        } catch (Exception e) {
//            e.printStackTrace();
//            throw new RuntimeException("Failed to fetch DG Fuel records: " + e.getMessage());
//        }
//    }


    @Override
    public List<MonthlyDGFuelingResponse> getAllDGFuelings(Integer petrolPumpId) {
        try {
            List<Object[]> result = expenseRepository.findExpensesGroupedByMonth(petrolPumpId);
            System.out.println("Total records fetched: " + result.size());

            result.forEach(row -> System.out.println("Fetched Record: " + Arrays.toString(row)));

            Map<String, List<DGFuelingResponse>> groupedByMonth = result.stream()
                    .map(row -> new Object[]{
                            row[0].toString().trim().replaceAll("\\s+", "-"),
                            new DGFuelingResponse(
                                    row[7] != null ? row[7].toString() : null,
                                    row[1] != null ? Integer.parseInt(row[1].toString()) : 0,
                                    row[2] != null ? Integer.parseInt(row[2].toString()) : 0,
                                    row[3] != null ? row[3].toString() : null,
                                    row[4] != null ? Double.parseDouble(row[4].toString()) : 0.0,
                                    row[5] != null ? Double.parseDouble(row[5].toString()) : 0.0,
                                    row[6] != null ? row[6].toString() : null,
                                    row[8] != null ? row[8].toString() : null
                            )
                    })
                    .collect(Collectors.groupingBy(
                            arr -> (String) arr[0],
                            Collectors.mapping(arr -> (DGFuelingResponse) arr[1], Collectors.toList())
                    ));

            List<MonthlyDGFuelingResponse> finalResponse = groupedByMonth.entrySet().stream()
                    .map(entry -> {
                        List<DGFuelingResponse> sortedList = entry.getValue().stream()
                                .sorted(Comparator.comparing(
                                        DGFuelingResponse::getCreatedDate,
                                        Comparator.reverseOrder()
                                ))
                                .collect(Collectors.toList());
                        return new MonthlyDGFuelingResponse(entry.getKey(), sortedList);
                    })
                    .sorted((m1, m2) -> {
                        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy", Locale.ENGLISH);
                        YearMonth ym1 = YearMonth.parse(m1.getMonth(), formatter);
                        YearMonth ym2 = YearMonth.parse(m2.getMonth(), formatter);
                        return ym2.compareTo(ym1); // Descending
                    })
                    .collect(Collectors.toList());

            System.out.println("Final Response Data: " + finalResponse);
            return finalResponse;

        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("Failed to fetch DG Fuel records: " + e.getMessage());
        }
    }


    @Override
    public void saveOtherExpenses(AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception {

        Optional<User> optionalUser = userRepository.findById(otherExpensesInput.getUserId());
        if (optionalUser.isEmpty()) {
            throw new RuntimeException("User not found with ID: " + otherExpensesInput.getUserId());
        }
        ExpenseDetails expenseDetails = new ExpenseDetails();

        expenseDetails.setPetrolPumpId(otherExpensesInput.getPetrolPumpId());
        expenseDetails.setUserId(otherExpensesInput.getUserId());
        expenseDetails.setTitle(otherExpensesInput.getTitle());
        expenseDetails.setExpenseType(EfuelConstants.OTHERS);
        expenseDetails.setIsActive(EfuelConstants.STATUS_ACTIVE);
        expenseDetails.setTotalAmount(otherExpensesInput.getAmount());
        expenseDetails.setDescription(otherExpensesInput.getDescription());
        expenseDetails.setExpenseDate(otherExpensesInput.getExpenseDate());
        expenseDetails.setCreatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
        expenseDetails.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());



        User user = optionalUser.get();
        Integer roleId = user.getRole().getId();

        if (roleId == 3) {
            expenseDetails.setStatus(EfuelConstants.APPROVED);
        } else {
            expenseDetails.setStatus(EfuelConstants.PENDING);
        }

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
        Optional<AdminApprovals> approvalOpt =
                adminApprovalsRepository.findByPetrolPumpIdAndApproveMandatoryAndIsActiveTrue(
                        otherExpensesInput.getPetrolPumpId(),
                        EfuelConstants.OTHER_EXPENSE
                );

        if (approvalOpt.isPresent() && Boolean.TRUE.equals(approvalOpt.get().getIsActive())) {
            notifyAdminOnExpenseCreatedByManager(user, expenseDetails, expenseDetails.getExpenseType());
        } else {
            log.info("Approval for {} expense not mandatory or inactive. Skipping notification.", expenseDetails.getExpenseType());
        }
    }



    public void notifyAdminOnExpenseCreatedByManager(User manager, ExpenseDetails expenseDetails, String expenseType) {
        if (manager.getRole().getId() == 3) {
            log.info("Admin created the expense. No notification sent.");
            return;
        }

      //  List<User> adminUsers = userRepository.findAdminsByPetrolPumpId(expenseDetails.getPetrolPumpId());
        List<UserResponseDTO> adminUsers=userService.getUsersByPumpAndRole(expenseDetails.getPetrolPumpId(),3);
        if (CollectionUtils.isEmpty(adminUsers)) {
            log.warn("No admins found to notify.");
            return;
        }

        NotificationDetails notificationDetails = new NotificationDetails();
        notificationDetails.setTitle(expenseType + " Expense Submitted");
        notificationDetails.setSubject("Manager " + manager.getFullName() + " submitted a " + expenseType + " expense.");
        notificationDetails.setNotificationType(expenseType.toUpperCase() + "_SUBMISSION");
        notificationDetails.setStatus(EfuelConstants.PENDING);
        notificationDetails.setPetrolPumpId(expenseDetails.getPetrolPumpId());
        notificationDetailsRepository.save(notificationDetails);

        NotificationRequestNew notification = new NotificationRequestNew();
        notification.setTitle(expenseType + " Expense Submitted");
        notification.setBody(manager.getFullName() + " submitted a " + expenseType + " expense pending your approval.");
       // notification.setData(Map.of(EfuelConstants.ACTION, "Other Expense Created"));

        List<String> deviceTokens = adminUsers.stream()
                .map(UserResponseDTO::getDeviceId)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());

        log.info("Device IDs: {}", deviceTokens);

        if (deviceTokens.isEmpty()) {
            log.warn("No admin device tokens found for {} expense notification.", expenseType);
            return;
        }

        notification.setDeviceTokens(deviceTokens);
        notification.setData(Map.of(
                "action","notifyAdminOnExpenseCreatedByManager",
                "type", expenseType.toUpperCase(),
                "status", EfuelConstants.PENDING,
                "expenseId", String.valueOf(expenseDetails.getId()),
                "notificationId", String.valueOf(notificationDetails.getId())
        ));

        String result = PushNotificationService.sendNotificationToMultipleDevices(notification);
        log.info("{} expense notification sent to admins: {}", expenseType, result);

        for (UserResponseDTO admin : adminUsers) {
            UserNoticeMapping mapping = new UserNoticeMapping();
            mapping.setReceiverId(admin.getUserId());
            mapping.setSenderId(manager.getId());
            mapping.setNotificationId(notificationDetails.getId());
            mapping.setIsRead(false);
            userNoticeMappingRepository.save(mapping);
        }
    }

    @Override
    public List<MonthlyOtherExpenseResponse> getOtherExpenseList(Integer petrolPumpId) {
        List<OtherExpenseResponse> expenses =
                expenseRepository.findOtherExpensesByPump(petrolPumpId, EfuelConstants.OTHERS);

        System.err.println(expenses.size());

        DateTimeFormatter formatter1 = DateTimeFormatter.ofPattern("dd/MM/yyyy[ HH:mm]");
        DateTimeFormatter formatter2 = DateTimeFormatter.ofPattern("dd-MM-yyyy[ HH:mm]");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        Map<String, List<OtherExpenseResponse>> groupedByMonth = expenses.stream()
                .map(exp -> {
                    String expenseDateStr = exp.getExpenseDate();

                    if (expenseDateStr == null || expenseDateStr.isBlank()) {
                        expenseDateStr = EfuelUtil.changeCurrentTimeToDateFromGmtToIST();
                    }

                    LocalDate date = null;
                    try {
                        try {
                            TemporalAccessor accessor = formatter1.parseBest(
                                    expenseDateStr,
                                    LocalDateTime::from,
                                    LocalDate::from
                            );
                            if (accessor instanceof LocalDateTime ldt) {
                                date = ldt.toLocalDate();
                            } else if (accessor instanceof LocalDate ld) {
                                date = ld;
                            }
                        } catch (Exception e1) {
                            TemporalAccessor accessor = formatter2.parseBest(
                                    expenseDateStr,
                                    LocalDateTime::from,
                                    LocalDate::from
                            );
                            if (accessor instanceof LocalDateTime ldt) {
                                date = ldt.toLocalDate();
                            } else if (accessor instanceof LocalDate ld) {
                                date = ld;
                            }
                        }
                    } catch (Exception e) {
                        throw new RuntimeException("Invalid date format: " + expenseDateStr);
                    }

                    String formattedDate = date.format(outputFormatter);

                    return new OtherExpenseResponse(
                            exp.getTitle(),
                            exp.getAmount(),        // ✅ already from DTO
                            exp.getStatus(),
                            exp.getExpenseId(),
                            formattedDate,
                            exp.getCreatedBy(),
                            exp.getRejectedReason()
                    );
                })
                .collect(Collectors.groupingBy(resp -> {
                    try {
                        LocalDate date = LocalDate.parse(resp.getExpenseDate(), outputFormatter);
                        String monthName = date.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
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
    public MediaExpenseResponse getMediaExpense(Integer expenseId, Integer petrolPumpId) throws Exception {
        Optional<ExpenseDetails> optional = expenseRepository.findByIdAndPetrolPumpId(expenseId, petrolPumpId);

        if (optional.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Expense not found for given ID and Petrol Pump ID");
        }

        ExpenseDetails expense = optional.get();
        String base64Receipt = null;
//        String base64Video = null;

//        if (expense.getDgFuelReceipt() != null) {
//            base64Receipt = retrieveImageHelper.getDecryptedImageAsBase64(expense.getDgFuelReceipt());
//        }

        return new MediaExpenseResponse(
                null,
                expense.getDgFuelReceipt(),
                expense.getVolume(),
                expense.getTotalAmount(),
                expense.getId()
        );
    }



    @Transactional
    public Map<String, Object> deleteExpenseById(Integer expenseId, Integer roleId) {
        ExpenseDetails expense = expenseRepository.findById(expenseId)
                .orElseThrow(() -> new EntityNotFoundException("Expense not found with ID: " + expenseId));

        SaleCalculation salesCalculation = saleCalculationRepository.findByPatrolPumpIdAndDate(
                expense.getPetrolPumpId(),
                expense.getExpenseDate()
        );
        if (salesCalculation != null) {
            return Map.of(EfuelConstants.MESSAGE, "You Cannot delete expense now, Already sales calculation done for this date: "+ expense.getExpenseDate(),
                    EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        }
        if (roleId == 3){
            expense.setIsActive(EfuelConstants.STATUS_INACTIVE);
            expenseRepository.save(expense);
            return Map.of(EfuelConstants.MESSAGE, "Expense deleted successfully",
                    EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        } else if (roleId == 1) {
            if (!EfuelConstants.PENDING.equalsIgnoreCase(expense.getStatus()) ||
                    !EfuelConstants.STATUS_ACTIVE.equalsIgnoreCase(expense.getIsActive())) {
                return Map.of(EfuelConstants.MESSAGE, "Only pending expenses can be deleted by managers",
                        EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            }
            expense.setIsActive(EfuelConstants.STATUS_INACTIVE);
            expenseRepository.save(expense);
            return Map.of(EfuelConstants.MESSAGE, "Expense deleted successfully",
                    EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        }else {
            return Map.of(EfuelConstants.MESSAGE, "Only admins and managers can delete expenses",
                    EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        }
    }

    @Override
    public void updateDGFuelling(Integer expenseId, DGFuelingInput dgFuellingInput,
                                 MultipartFile receiptImage) throws Exception {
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
        expenseRepository.save(expenseDetails);
    }

    @Override
    public ExpenseDetailsResponse getExpenseDetails(Integer expenseId, Integer petrolPumpId) {
        ExpenseDetailsResponse response = expenseRepository.findExpenseDetails(expenseId, petrolPumpId)
                .orElseThrow(() -> new RuntimeException(
                        "Expense not found for ID: " + expenseId + " and Petrol Pump ID: " + petrolPumpId));

        String base64Image = null;

//        if (expense.getBillImage() != null) {
//            try {
//
//                base64Image = retrieveImageHelper.getDecryptedImageAsBase64(expense.getBillImage());
//            } catch (Exception e) {
//                throw new RuntimeException("Failed to decrypt and load the image for expense ID: " + expenseId, e);
//            }
//        }
        return new ExpenseDetailsResponse(
                expense.getId(),
                expense.getExpenseType(),
                expense.getTitle(),
                expense.getTotalAmount(),
                expense.getDescription(),
                expense.getExpenseDate(),
                null,
                expense.getBillImage(),
                null,
                null,
                null
        );
        if (response.getBillImage() != null) {
            try {
                String base64Image = retrieveImageHelper.getDecryptedImageAsBase64(response.getBillImage());
                response.setBillImageBase64(base64Image);
            } catch (Exception e) {
                throw new RuntimeException("Failed to decrypt and load the image for expense ID: " + expenseId, e);
            }
        }
        return response;
    }


    @Override
    public void updateOtherExpenses(Integer expenseId, AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception {

        if (expenseId == null || expenseId <= 0) {
            throw new IllegalArgumentException("Invalid expense ID");
        }
        if (otherExpensesInput == null) {
            throw new IllegalArgumentException("Input data cannot be null");
        }
        if (otherExpensesInput.getRoleId() == null) {
            throw new IllegalArgumentException("Role ID is required for updating expenses");
        }
        if (otherExpensesInput.getRoleId() != 1 && otherExpensesInput.getRoleId() != 3) {
            throw new IllegalArgumentException("Only admins and managers can update expenses");
        }
        ExpenseDetails existingExpense = expenseRepository.findById(expenseId)
                .orElseThrow(() -> new RuntimeException("Expense not found for ID: " + expenseId));

        if (otherExpensesInput.getRoleId() == 1){
            if (existingExpense.getStatus().equalsIgnoreCase(EfuelConstants.PENDING)){
                // Allow update
                existingExpense.setPetrolPumpId(otherExpensesInput.getPetrolPumpId());
                existingExpense.setUserId(otherExpensesInput.getUserId());
                existingExpense.setExpenseDate(otherExpensesInput.getExpenseDate());
                existingExpense.setTitle(otherExpensesInput.getTitle());
                existingExpense.setExpenseType(EfuelConstants.OTHERS);
                existingExpense.setTotalAmount(otherExpensesInput.getAmount());
                existingExpense.setStatus(EfuelConstants.PENDING);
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
            } else {
                throw new RuntimeException("Managers can only update expenses with PENDING status");
            }
        }else if (otherExpensesInput.getRoleId() == 3){
            // Admin can update any expense
            existingExpense.setPetrolPumpId(otherExpensesInput.getPetrolPumpId());
            existingExpense.setUserId(otherExpensesInput.getUserId());
            existingExpense.setExpenseDate(otherExpensesInput.getExpenseDate());
            existingExpense.setTitle(otherExpensesInput.getTitle());
            existingExpense.setExpenseType(EfuelConstants.OTHERS);
            existingExpense.setTotalAmount(otherExpensesInput.getAmount());
            existingExpense.setStatus(EfuelConstants.APPROVED);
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
        } else {
            throw new RuntimeException("Only admins and managers can update expenses");
        }

    }



    @Override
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
        String startWithTime = startDate + " 00:00";
        String endWithTime = endDate + " 23:59";
        List<ExpenseDetailsResponse> expenses = expenseRepository.findExpensesForExcelAndPdfExport(petrolPumpId, startWithTime, endWithTime);
        if (CollectionUtils.isEmpty(expenses)){
            throw new RuntimeException(EfuelConstants.NO_EXPENSE_DATA_FOUND_FOR_THE_GIVEN_DATE_RANGE);
        }
        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Expense Details");

            // Header
            Row headerRow = sheet.createRow(0);
            headerRow.createCell(0).setCellValue("Title");
            headerRow.createCell(1).setCellValue("Description");
            headerRow.createCell(2).setCellValue("Amount");
            headerRow.createCell(3).setCellValue("Date");
            headerRow.createCell(4).setCellValue("Expense Type");

            // Data
            int rowIdx = 1;
            for (ExpenseDetailsResponse expense : expenses) {
                Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(expense.getTitle());
                row.createCell(1).setCellValue(expense.getDescription());
                row.createCell(2).setCellValue(expense.getAmount());
                row.createCell(3).setCellValue(expense.getExpenseDate());
                row.createCell(4).setCellValue(expense.getExpenseType());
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



    @Override
    public byte[] exportExpenseDetailsToPdf(Integer petrolPumpId, String startDate, String endDate) {
        String startWithTime = startDate + " 00:00";
        String endWithTime = endDate + " 23:59";
        List<ExpenseDetailsResponse> expenses = expenseRepository.findExpensesForExcelAndPdfExport(petrolPumpId, startWithTime, endWithTime);

        if (CollectionUtils.isEmpty(expenses)){
            throw new RuntimeException(EfuelConstants.NO_EXPENSE_DATA_FOUND_FOR_THE_GIVEN_DATE_RANGE);
        }

        try (ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            PdfWriter writer = new PdfWriter(out);
            PdfDocument pdfDoc = new PdfDocument(writer);
            Document document = new Document(pdfDoc);

            document.add(new Paragraph("Monthly Proof of Expense"));
            document.add(new Paragraph("From: " + startDate + " To: " + endDate));
            document.add(new Paragraph("\n"));

            Table table = new Table(5);
            table.addHeaderCell("Title");
            table.addHeaderCell("Description");
            table.addHeaderCell("Amount");
            table.addHeaderCell("Date");
            table.addHeaderCell("Expense type");

            for (ExpenseDetailsResponse expense : expenses) {
                // Use null-safe handling
                String title = expense.getTitle() != null ? expense.getTitle() : "N/A";
                String description = expense.getDescription() != null ? expense.getDescription() : "N/A";
                String amount = expense.getAmount() != null ? String.valueOf(expense.getAmount()) : "0.00";
                String date = expense.getExpenseDate() != null ? expense.getExpenseDate() : "";
                String expenseType = expense.getExpenseType() != null ? expense.getExpenseType() : "";

                table.addCell(title);
                table.addCell(description);
                table.addCell(amount);
                table.addCell(date);
                table.addCell(expenseType);
            }

            document.add(table);
            document.close();

            return out.toByteArray();
        } catch (IOException e) {
            throw new RuntimeException("Failed to generate PDF", e);
        }
    }

    @Override
    public Map<String, Object> getAllPendingExpenseDetails(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null){
                throw  new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<ExpenseDetailsResponse> responses = expenseRepository.getAllPendingExpense(petrolPumpId);
            if (CollectionUtils.isNotEmpty(responses)){
//                List<ExpenseDetailsResponse> updatedResponses = responses.stream().peek(r -> {
//                    try {
//
//                        // Set decrypted bill image base64
//                        if (r.getBillImage() != null) {
//                            r.setBillImageBase64(retrieveImageHelper.getDecryptedImageAsBase64(r.getBillImage()));
//                        }
//
//                        // Set decrypted DG fuel receipt base64
//                        if (r.getDgFuelReceipt() != null) {
//                            r.setDgFuelReceiptBase64(retrieveImageHelper.getDecryptedImageAsBase64(r.getDgFuelReceipt()));
//                        }
//                    } catch (Exception e) {
//                        throw new RuntimeException("Error processing image data for expense ID: " + r.getId(), e);
//                    }
//                }).toList();
                List<ExpenseDetailsResponse> updatedResponses = responses.stream().peek(response -> {
                    try {

                        // Set decrypted bill image base64
                        if (response.getBillImage() != null) {
                            response.setBillImageBase64(retrieveImageHelper.getDecryptedImageAsBase64(response.getBillImage()));
                        }

                        // Set decrypted DG fuel receipt base64
                        if (response.getDgFuelReceipt() != null) {
                            response.setDgFuelReceiptBase64(retrieveImageHelper.getDecryptedImageAsBase64(response.getDgFuelReceipt()));
                        }
                    } catch (Exception e) {
                        throw new RuntimeException("Error processing image data for expense ID: " + response.getId(), e);
                    }
                }).toList();
                return Map.of(EfuelConstants.MESSAGE, "All pending expense details.", "expense_data", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No pending expense details found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting pending expense details : {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> approveOrRejectExpenseDetails(Integer expenseId, String action, Integer approverId, String rejectionReason) {
        try {
            if (expenseId == null || action == null || approverId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            ExpenseDetails expenseDetails = expenseRepository.findById(expenseId)
                    .orElseThrow(() -> new RuntimeException(EfuelConstants.EXPENSE_DETAILS_NOT_FOUND));

            Integer managerId = expenseDetails.getUserId();
            User manager = userRepository.findById(managerId)
                    .orElseThrow(() -> new RuntimeException("Manager not found with ID: " + managerId));
            expenseDetails.setApproverId(approverId);
            if (action.equalsIgnoreCase(EfuelConstants.APPROVED)) {
                expenseDetails.setStatus(EfuelConstants.APPROVED);
            } else if (action.equalsIgnoreCase(EfuelConstants.REJECTED)) {
                expenseDetails.setStatus(EfuelConstants.REJECTED);
                expenseDetails.setRejectionReason(rejectionReason);
            } else {
                throw new RuntimeException("Please provide a valid action");
            }

            expenseRepository.save(expenseDetails);
            notifyManagerOnExpenseDecision(manager, approverId, expenseDetails, action);

            return Map.of(
                    EfuelConstants.MESSAGE, "Expense details " + action + " successfully",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );
        } catch (Exception e) {
            log.error("Error on approve/reject expense: {}", e.getMessage());
            throw e;
        }
    }


    private void notifyManagerOnExpenseDecision(User manager, Integer approverId, ExpenseDetails expenseDetails, String action) {
        if (manager.getDeviceId() == null) {
            log.warn("Device token not available for manager: {}", manager.getFullName());
            return;
        }

        String title = "Expense " + action;
        String body = "Your submitted expense has been " + action.toLowerCase() + ".";

        NotificationDetails notificationDetails = new NotificationDetails();
        notificationDetails.setTitle(title);
        notificationDetails.setSubject(body);
        notificationDetails.setNotificationType("EXPENSE_" + action.toUpperCase());
        notificationDetails.setStatus(action.toUpperCase());
        notificationDetails.setPetrolPumpId(expenseDetails.getPetrolPumpId());
        notificationDetails = notificationDetailsRepository.save(notificationDetails);

        NotificationRequestNew notification = new NotificationRequestNew();
        notification.setTitle(title);
        notification.setBody(body);
        notification.setDeviceTokens(List.of(manager.getDeviceId()));
//        notification.setData(Map.of(EfuelConstants.ACTION, action));

        notification.setData(Map.of(
                "type", "EXPENSE_" + action.toUpperCase(),
                "action","EXPENSE_"+action.toUpperCase(),
                "status", action.toUpperCase(),
                "expenseId", String.valueOf(expenseDetails.getId()),
                "notificationId", String.valueOf(notificationDetails.getId())
        ));

        String result = PushNotificationService.sendNotificationToMultipleDevices(notification);
        log.info("Expense {} notification sent to manager {}: {}", action, manager.getFullName(), result);

        UserNoticeMapping mapping = new UserNoticeMapping();
        mapping.setReceiverId(manager.getId());
        mapping.setSenderId(approverId);
        mapping.setNotificationId(notificationDetails.getId());
        mapping.setIsRead(false);
        userNoticeMappingRepository.save(mapping);
    }




}
