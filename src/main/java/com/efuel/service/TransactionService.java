package com.efuel.service;

import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@Service
public interface TransactionService {

    Map<String, Object> getAllTransactionTypeAcceptByPetrolPump(Integer petrolPumpId);

}
