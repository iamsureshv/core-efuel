package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.PaymentInput;
import com.efuel.model.Customer;
import com.efuel.model.Payment;
import com.efuel.repository.CustomerRepository;
import com.efuel.repository.PaymentRepository;
import com.efuel.response.PaymentReportResponse;
import com.efuel.service.PaymentService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;

@RequiredArgsConstructor
@Slf4j
@Service
public class PaymetServiceImpl implements PaymentService {


    private final PaymentRepository paymentRepository;
    private final CustomerRepository customerRepository;


    @Transactional
    @Override
    public Map<String, Object> confirmPayment(PaymentInput paymentInput) {
        try {
            if (isAValidPaymentInput(paymentInput)){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            if (paymentInput.getRoleId() == 1){
                Payment payment = Payment.builder()
                        .paymentType(paymentInput.getPaymentType())
                        .date(paymentInput.getDate())
                        .amount(paymentInput.getAmount())
                        .transactionNumber(paymentInput.getTransactionNumber())
                        .remark(paymentInput.getRemark())
                        .status(EfuelConstants.PENDING)
                        .creditCustomerId(paymentInput.getCreditCustomerId())
                        .petrolPumpId(paymentInput.getPetrolPumpId())
                        .userId(paymentInput.getUserId()).build();

                Payment savePayment = paymentRepository.save(payment);
                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully. Awaiting for admin approval", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            if (paymentInput.getRoleId() == 3){
                Payment payment = Payment.builder()
                        .paymentType(paymentInput.getPaymentType())
                        .date(paymentInput.getDate())
                        .amount(paymentInput.getAmount())
                        .transactionNumber(paymentInput.getTransactionNumber())
                        .remark(paymentInput.getRemark())
                        .status(EfuelConstants.APPROVED)
                        .creditCustomerId(paymentInput.getCreditCustomerId())
                        .petrolPumpId(paymentInput.getPetrolPumpId())
                        .userId(paymentInput.getUserId()).build();
                Payment savePayment = paymentRepository.save(payment);
                Customer customer = customerRepository.findById(paymentInput.getCreditCustomerId()).orElseThrow(()-> new RuntimeException("Customer not found"));
                customer.setLimitAmount(customer.getLimitAmount() - paymentInput.getAmount());
                customerRepository.save(customer);
                return Map.of(EfuelConstants.MESSAGE, "Payment details submitted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }


        } catch (Exception e) {
            log.error("error occur on confirm payment: {}",e.getMessage());
            throw e;
        }
        return Map.of();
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

    private static boolean isAValidPaymentInput(PaymentInput paymentInput) {
        return paymentInput == null || paymentInput.getRoleId() == null || paymentInput.getPaymentType() == null || paymentInput.getAmount() == null
                || paymentInput.getRemark() == null || paymentInput.getDate() == null || paymentInput.getTransactionNumber() == null
                || paymentInput.getUserId() == null || paymentInput.getCreditCustomerId() == null || paymentInput.getPetrolPumpId() == null;
    }
}
