package com.efuel.service;

import com.efuel.input.PaymentInput;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@Service
public interface PaymentService {

    Map<String, Object> confirmPayment(PaymentInput paymentInput);

    Map<String, Object> getAllPaymentReceived(Integer petrolPumpId, Integer customerId);

    Map<String, Object> getAllPendingCreditPaymentDetails(Integer petrolPumpId);

    Map<String, Object> approvedOrRejectCreditPayment(Integer paymentId, String status, String remark);

    Map<String, Object> updatePayment(Integer paymentId, PaymentInput paymentInput);

    Map<String, Object> deletePayment(Integer paymentId);

    Map<String, Object> confirmPaymentExcelUpload(MultipartFile file, Integer petrolPumpId);
}
