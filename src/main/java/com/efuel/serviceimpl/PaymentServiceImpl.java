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
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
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


    @Transactional
    @Override
    public Map<String, Object> confirmPayment(PaymentInput paymentInput) {
        try {
            if (isAValidPaymentInput(paymentInput)) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            int roleId = paymentInput.getRoleId();
            log.info("Role ID received: {}", roleId);

            if (roleId == 1 && paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.ONLINE_PAYMENT)) {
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
            else if (roleId == 1 && !paymentInput.getPaymentType().equalsIgnoreCase(EfuelConstants.ONLINE_PAYMENT)){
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

                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully.",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            else if (roleId == 3) {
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


    @Override
    public Map<String, Object> getAllPaymentReceived(Integer petrolPumpId, Integer customerId) {
        try {
            if (petrolPumpId == null || customerId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            // Calculate 6 months ago
            LocalDate sixMonthsAgo = LocalDate.now().minusMonths(6);
            String sixMonthsAgoStr = sixMonthsAgo.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));

            // Call repository method
            List<PaymentReportResponse> responses = paymentRepository.getLast6MonthsPaymentReport(
                    petrolPumpId,
                    customerId,
                    sixMonthsAgoStr
            );
            if (CollectionUtils.isNotEmpty(responses)){
                return Map.of(EfuelConstants.MESSAGE, "Last 6 month payment history", "payment_recive_list",responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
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

    private static boolean isAValidPaymentInput(PaymentInput paymentInput) {
        return paymentInput == null || paymentInput.getRoleId() == null || paymentInput.getPaymentType() == null || paymentInput.getAmount() == null
                || paymentInput.getRemark() == null || paymentInput.getDate() == null || paymentInput.getTransactionNumber() == null
                || paymentInput.getUserId() == null || paymentInput.getCreditCustomerId() == null || paymentInput.getPetrolPumpId() == null;
    }
}
