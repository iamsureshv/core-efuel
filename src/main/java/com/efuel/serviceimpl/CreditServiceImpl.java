package com.efuel.serviceimpl;

import com.efuel.input.FuelTypeCreditInput;
import com.efuel.model.CreditDetails;
import com.efuel.repository.CreditRepository;
import com.efuel.service.CreditService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CreditServiceImpl implements CreditService {

    private final CreditRepository creditRepository;


    @Override
    public List<CreditDetails> initiateCreditForFuel(FuelTypeCreditInput request) {
        return List.of();
    }
}
