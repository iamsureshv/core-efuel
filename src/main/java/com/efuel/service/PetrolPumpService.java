package com.efuel.service;

import com.efuel.input.PetrolPumpRequest;
import org.springframework.stereotype.Service;

import java.util.Map;

@Service
public interface PetrolPumpService {

    Map<String, Object> registerPetrolPump(PetrolPumpRequest request);
}
