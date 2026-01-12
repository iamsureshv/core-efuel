package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.input.PaymentInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.CreditPaymentCustomerResponse;
import com.efuel.response.PaymentReportResponse;
import com.efuel.service.PaymentService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.*;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@RequiredArgsConstructor
@Slf4j
@Service
public class PaymentServiceImpl implements PaymentService {


    private final PaymentRepository paymentRepository;
    private final CustomerRepository customerRepository;
    private final NotificationDetailsRepository notificationDetailsRepository;
    private final UserRepository userRepository;
    private final UserNoticeMappingRepository userNoticeMappingRepository;
    private final ShiftRepository shiftRepository;
    private final SaleCalculationRepository saleCalculationRepository;


//    @Transactional
//    @Override
//    public Map<String, Object> confirmPayment(PaymentInput paymentInput) {
//        try {
//            if (isAValidPaymentInput(paymentInput)) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            int roleId = paymentInput.getRoleId();
//            log.info("Role ID received: {}", roleId);
//
//            if (roleId == 1 && paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.ONLINE_PAYMENT)) {
//                Payment payment = Payment.builder()
//                        .paymentType(paymentInput.getPaymentType())
//                        .date(paymentInput.getDate())
//                        .amount(paymentInput.getAmount())
//                        .transactionNumber(paymentInput.getTransactionNumber())
//                        .remark(paymentInput.getRemark())
//                        .status(EfuelConstants.PENDING)
//                        .creditCustomerId(paymentInput.getCreditCustomerId())
//                        .petrolPumpId(paymentInput.getPetrolPumpId())
//                        .userId(paymentInput.getUserId())
//                        .build();
//
//                paymentRepository.save(payment);
//
//                // push notification to admin for approval can be added here
//
//                List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(Set.of(paymentInput.getPetrolPumpId()));
//
//                String body = "A new payment of amount " + paymentInput.getAmount() + " is pending for approval.";
//
//                NotificationDetails notification = new NotificationDetails();
//                notification.setTitle("Confirm Payment");
//                notification.setSubject(body);
//                notification.setNotificationType("Payment");
//                notification.setStatus("Active");
//                notification.setPetrolPumpId(paymentInput.getPetrolPumpId());
//                notification = notificationDetailsRepository.save(notification);
//
//                List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();
//                for (User user : adminManagerUsers) {
//                    UserNoticeMapping mapping = new UserNoticeMapping();
//                    mapping.setIsRead(false);
//                    mapping.setSenderId(null);
//                    mapping.setReceiverId(user.getId());
//                    mapping.setNotificationId(notification.getId());
//                    userNoticMapingList.add(mapping);
//                }
//                userNoticeMappingRepository.saveAll(userNoticMapingList);
//
//                List<String> deviceTokens = adminManagerUsers.stream()
//                        .map(User::getDeviceId)
//                        .filter(Objects::nonNull)
//                        .distinct()
//                        .toList();
//
//                NotificationRequestNew pushNotification = new NotificationRequestNew();
//                pushNotification.setDeviceTokens(deviceTokens);
//                pushNotification.setTitle(notification.getTitle());
//                pushNotification.setBody(body);
//                pushNotification.setData(Map.of(EfuelConstants.ACTION, EfuelConstants.PAYMENT));
//                PushNotificationService.sendNotificationToMultipleDevices(pushNotification);
//
//                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully.",
//                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            }
//            else if (roleId == 1 && !paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.ONLINE_PAYMENT)){
//
//                // check input date is yesterday or today
//                Payment payment = Payment.builder()
//                        .paymentType(paymentInput.getPaymentType())
//                        .date(paymentInput.getDate())
//                        .amount(paymentInput.getAmount())
//                        .transactionNumber(paymentInput.getTransactionNumber())
//                        .remark(paymentInput.getRemark())
//                        .status(EfuelConstants.APPROVED)
//                        .creditCustomerId(paymentInput.getCreditCustomerId())
//                        .petrolPumpId(paymentInput.getPetrolPumpId())
//                        .userId(paymentInput.getUserId())
//                        .build();
//
//                paymentRepository.save(payment);
//
//                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully.",
//                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            }
//            else if (roleId == 3) {
//                Payment payment = Payment.builder()
//                        .paymentType(paymentInput.getPaymentType())
//                        .date(paymentInput.getDate())
//                        .amount(paymentInput.getAmount())
//                        .transactionNumber(paymentInput.getTransactionNumber())
//                        .remark(paymentInput.getRemark())
//                        .status(EfuelConstants.APPROVED)
//                        .creditCustomerId(paymentInput.getCreditCustomerId())
//                        .petrolPumpId(paymentInput.getPetrolPumpId())
//                        .userId(paymentInput.getUserId())
//                        .build();
//
//                paymentRepository.save(payment);
//
//                Customer customer = customerRepository.findById(paymentInput.getCreditCustomerId())
//                        .orElseThrow(() -> new RuntimeException("Customer not found"));
//
//                customer.setDueAmount(customer.getDueAmount() - paymentInput.getAmount());
//                customerRepository.save(customer);
//
//                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully",
//                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            } else {
//                throw new RuntimeException("Invalid role ID provided.");
//            }
//
//        } catch (Exception e) {
//            log.error("error occur on confirm payment: {}", e.getMessage());
//            throw e;
//        }
//    }


    @Transactional
    @Override
    public Map<String, Object> confirmPayment(PaymentInput paymentInput) {
        try {
            if (isAValidPaymentInput(paymentInput)) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            int roleId = paymentInput.getRoleId();
            log.info("Role ID received: {}", roleId);

            if (roleId == 1 && (paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.ONLINE_PAYMENT) || paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.UPI))) {
                Payment payment = Payment.builder()
                        .paymentType(paymentInput.getPaymentType())
                        .date(paymentInput.getDate())
                        .amount(paymentInput.getAmount())
                        .transactionNumber(paymentInput.getTransactionNumber())
                        .remark(paymentInput.getRemark())
                        .status(EfuelConstants.PENDING)
                        .creditCustomerId(paymentInput.getCreditCustomerId())
                        .petrolPumpId(paymentInput.getPetrolPumpId())
                        .userId(paymentInput.getUserId())
                        .build();

                paymentRepository.save(payment);

                // push notification to admin for approval can be added here

                List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(Set.of(paymentInput.getPetrolPumpId()));

                String body = "A new payment of amount " + paymentInput.getAmount() + " is pending for approval.";

                NotificationDetails notification = new NotificationDetails();
                notification.setTitle("Confirm Payment");
                notification.setSubject(body);
                notification.setNotificationType("Payment");
                notification.setStatus("Active");
                notification.setPetrolPumpId(paymentInput.getPetrolPumpId());
                notification = notificationDetailsRepository.save(notification);

                List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();
                for (User user : adminManagerUsers) {
                    UserNoticeMapping mapping = new UserNoticeMapping();
                    mapping.setIsRead(false);
                    mapping.setSenderId(null);
                    mapping.setReceiverId(user.getId());
                    mapping.setNotificationId(notification.getId());
                    userNoticMapingList.add(mapping);
                }
                userNoticeMappingRepository.saveAll(userNoticMapingList);

                List<String> deviceTokens = adminManagerUsers.stream()
                        .map(User::getDeviceId)
                        .filter(Objects::nonNull)
                        .distinct()
                        .toList();

                NotificationRequestNew pushNotification = new NotificationRequestNew();
                pushNotification.setDeviceTokens(deviceTokens);
                pushNotification.setTitle(notification.getTitle());
                pushNotification.setBody(body);
                pushNotification.setData(Map.of(EfuelConstants.ACTION, EfuelConstants.PAYMENT));
                PushNotificationService.sendNotificationToMultipleDevices(pushNotification);

                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully.",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            else if (roleId == 1 && paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.CASH) ){
//                (!paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.ONLINE_PAYMENT) || !paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.UPI))

                DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
                LocalDate parsedDate = LocalDate.parse(paymentInput.getDate(), formatter);
//                LocalDateTime parsedDateTime = parsedDate.atStartOfDay();

                // check input date is yesterday

                Boolean isYesterday = isYesterday(parsedDate);
                if (!isYesterday){
                    Payment payment = Payment.builder()
                            .paymentType(paymentInput.getPaymentType())
                            .date(paymentInput.getDate())
                            .amount(paymentInput.getAmount())
                            .transactionNumber(paymentInput.getTransactionNumber())
                            .remark(paymentInput.getRemark())
                            .status(EfuelConstants.APPROVED)
                            .creditCustomerId(paymentInput.getCreditCustomerId())
                            .petrolPumpId(paymentInput.getPetrolPumpId())
                            .userId(paymentInput.getUserId())
                            .build();

                    paymentRepository.save(payment);

                    Customer customer = customerRepository.findById(paymentInput.getCreditCustomerId())
                        .orElseThrow(() -> new RuntimeException("Customer not found"));

                    customer.setDueAmount(customer.getDueAmount() - paymentInput.getAmount());
                    customerRepository.save(customer);

                    return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully.",
                            EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                }

                // add payment entry
                Payment payment = Payment.builder()
                        .paymentType(paymentInput.getPaymentType())
                        .date(paymentInput.getDate())
                        .amount(paymentInput.getAmount())
                        .transactionNumber(paymentInput.getTransactionNumber())
                        .remark(paymentInput.getRemark())
                        .status(EfuelConstants.APPROVED)
                        .creditCustomerId(paymentInput.getCreditCustomerId())
                        .petrolPumpId(paymentInput.getPetrolPumpId())
                        .userId(paymentInput.getUserId())
                        .build();
                 paymentRepository.save(payment);

                Customer customer = customerRepository.findById(paymentInput.getCreditCustomerId())
                        .orElseThrow(() -> new RuntimeException("Customer not found"));

                customer.setDueAmount(customer.getDueAmount() - paymentInput.getAmount());
                customerRepository.save(customer);

                // update sales calculation closing balance for yesterday
                SaleCalculation saleCalculation = saleCalculationRepository.findByPatrolPumpIdAndDate(paymentInput.getPetrolPumpId(), paymentInput.getDate());
                if (saleCalculation != null){
                    Double newClosingBalance = saleCalculation.getClosingBalance() + paymentInput.getAmount();
                    saleCalculation.setClosingBalance(newClosingBalance);
                    saleCalculationRepository.save(saleCalculation);
                }

                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully.",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

            }
            else if (roleId == 3) {
                // check input date is yesterday

                DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
                LocalDate parsedDate = LocalDate.parse(paymentInput.getDate(), formatter);
                // check input date is yesterday

                Boolean isYesterday = isYesterday(parsedDate);

                if (isYesterday && paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.CASH)){
                    // save payment for yesterday cash payment
                    Payment payment = Payment.builder()
                            .paymentType(paymentInput.getPaymentType())
                            .date(paymentInput.getDate())
                            .amount(paymentInput.getAmount())
                            .transactionNumber(paymentInput.getTransactionNumber())
                            .remark(paymentInput.getRemark())
                            .status(EfuelConstants.APPROVED)
                            .creditCustomerId(paymentInput.getCreditCustomerId())
                            .petrolPumpId(paymentInput.getPetrolPumpId())
                            .userId(paymentInput.getUserId())
                            .build();

                    paymentRepository.save(payment);

                    Customer customer = customerRepository.findById(paymentInput.getCreditCustomerId())
                            .orElseThrow(() -> new RuntimeException("Customer not found"));

                    customer.setDueAmount(customer.getDueAmount() - paymentInput.getAmount());
                    customerRepository.save(customer);

                    // update sales calculation closing balance for yesterday
                    SaleCalculation saleCalculation = saleCalculationRepository.findByPatrolPumpIdAndDate(paymentInput.getPetrolPumpId(), paymentInput.getDate());
                    if (saleCalculation != null){
                        Double newClosingBalance = saleCalculation.getClosingBalance() + paymentInput.getAmount();
                        saleCalculation.setClosingBalance(newClosingBalance);
                        saleCalculationRepository.save(saleCalculation);
                    }

                    return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully.",
                            EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                }

                Payment payment = Payment.builder()
                        .paymentType(paymentInput.getPaymentType())
                        .date(paymentInput.getDate())
                        .amount(paymentInput.getAmount())
                        .transactionNumber(paymentInput.getTransactionNumber())
                        .remark(paymentInput.getRemark())
                        .status(EfuelConstants.APPROVED)
                        .creditCustomerId(paymentInput.getCreditCustomerId())
                        .petrolPumpId(paymentInput.getPetrolPumpId())
                        .userId(paymentInput.getUserId())
                        .build();

                paymentRepository.save(payment);

                Customer customer = customerRepository.findById(paymentInput.getCreditCustomerId())
                        .orElseThrow(() -> new RuntimeException("Customer not found"));

                customer.setDueAmount(customer.getDueAmount() - paymentInput.getAmount());
                customerRepository.save(customer);

                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            } else {
                throw new RuntimeException("Invalid role ID provided.");
            }

        } catch (Exception e) {
            log.error("error occur on confirm payment: {}", e.getMessage());
            throw e;
        }
    }


    private boolean isYesterday(LocalDate date) {
        LocalDate yesterday = LocalDate.now().minusDays(1);
        return date.equals(yesterday);
    }




    @Override
    public Map<String, Object> getAllPaymentReceived(Integer petrolPumpId, Integer customerId) {
        try {
            if (petrolPumpId == null || customerId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            // Calculate 12 months ago
            LocalDate sixMonthsAgo = LocalDate.now().minusMonths(12);
            String sixMonthsAgoStr = sixMonthsAgo.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));

            // Call repository method
            List<PaymentReportResponse> responses = paymentRepository.getLast6MonthsPaymentReport(
                    petrolPumpId,
                    customerId,
                    sixMonthsAgoStr
            );
            if (CollectionUtils.isNotEmpty(responses)){
                return Map.of(EfuelConstants.MESSAGE, "Last 12 month payment history", "payment_recive_list",responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "payment history not available", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting payment recived data: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAllPendingCreditPaymentDetails(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<CreditPaymentCustomerResponse> responses = paymentRepository.getAllPendingCreditPayment(petrolPumpId);
            if (CollectionUtils.isNotEmpty(responses)){
                return Map.of(EfuelConstants.MESSAGE, "All pending credit payment details", "pending_credit_payment_list", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No pending credit payment details available", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting pending credit payment details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> approvedOrRejectCreditPayment(Integer paymentId, String status, String remark) {
        try {
            if (paymentId == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Payment payment = paymentRepository.findById(paymentId).orElseThrow(()-> new RuntimeException(EfuelConstants.PAYMENT_NOT_FOUND));
            if (payment != null){
                Customer customer = customerRepository.findById(payment.getCreditCustomerId()).orElseThrow(()-> new RuntimeException("Customer not found"));
                if (status.equalsIgnoreCase(EfuelConstants.APPROVED)){
                    payment.setStatus(EfuelConstants.APPROVED);
                    Payment savePayment = paymentRepository.save(payment);
                    customer.setDueAmount(customer.getDueAmount() - payment.getAmount());
                    customerRepository.save(customer);

                    // Get all users who belong to the same petrol pump (shift users + others)
                    List<Shift> activeShifts = shiftRepository.findActiveShiftsByPetrolPumpId(savePayment.getPetrolPumpId());

                    List<User> managerUsers = activeShifts.stream()
                            .map(Shift::getUser)
                            .filter(Objects::nonNull)
                            .filter(u -> u.getRole() != null && u.getRole().getId() == 1) // only managers
                            .toList();

                    if (!managerUsers.isEmpty()) {
                        List<String> deviceTokens = managerUsers.stream()
                                .map(User::getDeviceId)
                                .filter(Objects::nonNull)
                                .distinct()
                                .toList();

                        String body = "Payment of amount " + savePayment.getAmount() + "Of customer "+ customer.getName()+ " has been approved.";

                        NotificationDetails notification = new NotificationDetails();
                        notification.setTitle("Confirm Payment Approved");
                        notification.setSubject(body);
                        notification.setNotificationType("Payment");
                        notification.setStatus("Active");
                        notification.setPetrolPumpId(savePayment.getPetrolPumpId());
                        notification = notificationDetailsRepository.save(notification);

                        List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();
                        for (User user : managerUsers) {
                            UserNoticeMapping mapping = new UserNoticeMapping();
                            mapping.setIsRead(false);
                            mapping.setSenderId(null);
                            mapping.setReceiverId(user.getId());
                            mapping.setNotificationId(notification.getId());
                            userNoticMapingList.add(mapping);
                        }
                        userNoticeMappingRepository.saveAll(userNoticMapingList);

                        NotificationRequestNew pushNotification = new NotificationRequestNew();
                        pushNotification.setDeviceTokens(deviceTokens);
                        pushNotification.setTitle(notification.getTitle());
                        pushNotification.setBody(body);
                        pushNotification.setData(Map.of(EfuelConstants.ACTION, EfuelConstants.PAYMENT));

                        PushNotificationService.sendNotificationToMultipleDevices(pushNotification);
                    }

                    return Map.of(EfuelConstants.MESSAGE, "Approved successfully",EfuelConstants.STATUS,EfuelConstants.STATUS_SUCCESS);
                }
                else if (status.equalsIgnoreCase(EfuelConstants.REJECTED)){
                    if (remark == null){
                        throw new RuntimeException(EfuelConstants.PLEASE_PROVIDE_REMARK);
                    }
                    payment.setStatus(EfuelConstants.REJECTED);
                    payment.setRemark(remark);
                    Payment savePayment = paymentRepository.save(payment);

                    // Get all users who belong to the same petrol pump (shift users + others)
                    List<Shift> activeShifts = shiftRepository.findActiveShiftsByPetrolPumpId(savePayment.getPetrolPumpId());

                    List<User> managerUsers = activeShifts.stream()
                            .map(Shift::getUser)
                            .filter(Objects::nonNull)
                            .filter(u -> u.getRole() != null && u.getRole().getId() == 1) // only managers
                            .toList();

                    if (!managerUsers.isEmpty()) {
                        List<String> deviceTokens = managerUsers.stream()
                                .map(User::getDeviceId)
                                .filter(Objects::nonNull)
                                .distinct()
                                .toList();

                        String body = "Payment of amount " + savePayment.getAmount() + "Of customer "+ customer.getName()+" has been rejected.";

                        NotificationDetails notification = new NotificationDetails();
                        notification.setTitle("Confirm Payment Rejected");
                        notification.setSubject(body);
                        notification.setNotificationType("Payment");
                        notification.setStatus("Active");
                        notification.setPetrolPumpId(savePayment.getPetrolPumpId());
                        notification = notificationDetailsRepository.save(notification);

                        List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();
                        for (User user : managerUsers) {
                            UserNoticeMapping mapping = new UserNoticeMapping();
                            mapping.setIsRead(false);
                            mapping.setSenderId(null);
                            mapping.setReceiverId(user.getId());
                            mapping.setNotificationId(notification.getId());
                            userNoticMapingList.add(mapping);
                        }
                        userNoticeMappingRepository.saveAll(userNoticMapingList);

                        NotificationRequestNew pushNotification = new NotificationRequestNew();
                        pushNotification.setDeviceTokens(deviceTokens);
                        pushNotification.setTitle(notification.getTitle());
                        pushNotification.setBody(body);
                        pushNotification.setData(Map.of(EfuelConstants.ACTION, EfuelConstants.PAYMENT));

                        PushNotificationService.sendNotificationToMultipleDevices(pushNotification);
                    }
                    return Map.of(EfuelConstants.MESSAGE, "Rejected successfully",EfuelConstants.STATUS,EfuelConstants.STATUS_SUCCESS);
                }else {
                    throw new RuntimeException(EfuelConstants.PLEASE_PROVIDE_VALID_ACTION);
                }
            }
            return Map.of(EfuelConstants.MESSAGE, "Payment details not found",EfuelConstants.STATUS,EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on approve or reject credit payment details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    @Transactional
    public Map<String, Object> updatePayment(Integer paymentId, PaymentInput paymentInput) {
        Payment existingPayment = paymentRepository.findById(paymentId)
                .orElseThrow(() -> new RuntimeException("Payment not found"));
        existingPayment.setPaymentType(paymentInput.getPaymentType());
        existingPayment.setDate(paymentInput.getDate());
        existingPayment.setAmount(paymentInput.getAmount());
        existingPayment.setTransactionNumber(paymentInput.getTransactionNumber());
        existingPayment.setRemark(paymentInput.getRemark());
        existingPayment.setCreditCustomerId(paymentInput.getCreditCustomerId());
        existingPayment.setPetrolPumpId(paymentInput.getPetrolPumpId());
        existingPayment.setUserId(paymentInput.getUserId());
        existingPayment.setStatus(paymentInput.getStatus());

        paymentRepository.save(existingPayment);

        return Map.of(EfuelConstants.MESSAGE, "Payment updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
    }

    @Override
    @Transactional
    public Map<String, Object> deletePayment(Integer paymentId) {
        Payment payment = paymentRepository.findById(paymentId)
                .orElseThrow(() -> new RuntimeException("Payment not found"));

        paymentRepository.delete(payment);

        return Map.of(EfuelConstants.MESSAGE, "Payment deleted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> confirmPaymentExcelUpload(MultipartFile file, Integer petrolPumpId) {
        try {
            if (file == null || file.isEmpty() || petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            Workbook workbook = WorkbookFactory.create(file.getInputStream());
            Sheet sheet = workbook.getSheetAt(0);
            Iterator<Row> rows = sheet.iterator();

            int successCount = 0;
            int failureCount = 0;
            List<String> failedRows = new ArrayList<>();

            // --- Helper to safely extract string from any cell ---
            java.util.function.Function<Cell, String> getCellString = cell -> {
                if (cell == null) return null;
                try {
                    switch (cell.getCellType()) {
                        case STRING:
                            return cell.getStringCellValue().trim();

                        case NUMERIC:
                            if (DateUtil.isCellDateFormatted(cell)) {
                                return new java.text.SimpleDateFormat("dd-MM-yyyy")
                                        .format(cell.getDateCellValue());
                            } else {
                                double val = cell.getNumericCellValue();
                                return (val % 1 == 0) ? String.valueOf((long) val) : String.valueOf(val);
                            }

                        case BOOLEAN:
                            return String.valueOf(cell.getBooleanCellValue());

                        case FORMULA:
                            try {
                                return cell.getStringCellValue().trim();
                            } catch (Exception e) {
                                return String.valueOf(cell.getNumericCellValue());
                            }

                        default:
                            return null;
                    }
                } catch (Exception e) {
                    return null;
                }
            };

            // Skip header
            if (rows.hasNext()) rows.next();

            while (rows.hasNext()) {
                Row row = rows.next();

                try {
                    String date = getCellString.apply(row.getCell(0));             // "dd-MM-yyyy"
                    String customerMobile = getCellString.apply(row.getCell(1));   // Customer mobile
                    String paymentType = getCellString.apply(row.getCell(2));      // Cash/Online
                    String amountStr = getCellString.apply(row.getCell(3));        // Amount
                    String transactionNo = getCellString.apply(row.getCell(4));    // Transaction no
                    String adminEmail = getCellString.apply(row.getCell(5));       // Admin email

                    if (customerMobile == null || adminEmail == null || amountStr == null) {
                        failureCount++;
                        failedRows.add("Missing required data in row " + row.getRowNum());
                        continue;
                    }

                    Double amount = null;
                    try {
                        amount = Double.valueOf(amountStr);
                    } catch (NumberFormatException nfe) {
                        failureCount++;
                        failedRows.add("Invalid amount format in row " + row.getRowNum() + ": " + amountStr);
                        continue;
                    }

                    // Fetch linked IDs
                    Customer customer = customerRepository.findByPhoneNumber(customerMobile).orElse(null);
                    User user = userRepository.findByEmailId(adminEmail).orElse(null);

                    if (customer == null || user == null) {
                        failureCount++;
                        failedRows.add("Invalid customer or user in row " + row.getRowNum());
                        continue;
                    }

                    // Build Payment
                    Payment payment = Payment.builder()
                            .paymentType(paymentType)
                            .amount(amount)
                            .transactionNumber(transactionNo)
                            .date(date)
                            .status(EfuelConstants.APPROVED)
                            .petrolPumpId(petrolPumpId)
                            .userId(user.getId())
                            .creditCustomerId(customer.getId())
                            .build();

                    paymentRepository.save(payment);
                    successCount++;

                } catch (Exception ex) {
                    failureCount++;
                    failedRows.add("Row " + row.getRowNum() + " error: " + ex.getMessage());
                }
            }

            workbook.close();

            return Map.of(
                    EfuelConstants.MESSAGE, "Confirm Payment Excel upload processed",
                    "successful_records", successCount,
                    "failed_records", failureCount,
                    "failed_rows_details", failedRows,
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );

        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("Failed to process Excel: " + e.getMessage(), e);
        }
    }



    private static boolean isAValidPaymentInput(PaymentInput paymentInput) {
        return paymentInput == null || paymentInput.getRoleId() == null || paymentInput.getPaymentType() == null || paymentInput.getAmount() == null
                || paymentInput.getRemark() == null || paymentInput.getDate() == null || paymentInput.getTransactionNumber() == null
                || paymentInput.getUserId() == null || paymentInput.getCreditCustomerId() == null || paymentInput.getPetrolPumpId() == null;
    }
}
