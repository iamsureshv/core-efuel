package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.model.TransactionType;
import com.efuel.repository.TransactionTypeRepository;
import com.efuel.service.TransactionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class TransactionServiceImpl implements TransactionService {


    private final TransactionTypeRepository transactionTypeRepository;

    @Override
    public Map<String, Object> getAllTransactionTypeAcceptByPetrolPump(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<TransactionType> transactionTypesList = transactionTypeRepository.
                    findByPetrolPumpId(petrolPumpId);

            if (CollectionUtils.isNotEmpty(transactionTypesList)){
                return Map.of(EfuelConstants.MESSAGE, "All transaction type list", "Transaction_type_list", transactionTypesList, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }else {
                return Map.of(EfuelConstants.MESSAGE, "No transaction type list found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

            }
        } catch (Exception e) {
            log.error("Error on getting transaction type accepted by petrol pump : {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> createTransactionPayment(String transactionPaymentInput, MultipartFile ccmsFile, MultipartFile itpsFile, MultipartFile upiPaymentFile, MultipartFile onlinePaymentFile, MultipartFile bankOrCdmsFile) {
        return Map.of();
    }
}
