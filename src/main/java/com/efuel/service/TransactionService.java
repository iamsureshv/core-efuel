package com.efuel.service;

import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@Service
public interface TransactionService {

    Map<String, Object> getAllTransactionTypeAcceptByPetrolPump(Integer petrolPumpId);

    Map<String, Object> createTransactionPayment(String transactionPaymentInput, MultipartFile ccmsFile, MultipartFile itpsFile,
                                                 MultipartFile upiPaymentFile, MultipartFile onlinePaymentFile, MultipartFile bankOrCdmsFile);
}
