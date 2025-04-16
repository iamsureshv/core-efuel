package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.PetrolPumpRequest;
import com.efuel.model.PetrolPump;
import com.efuel.repository.PetrolPumpRepository;
import com.efuel.service.PetrolPumpService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class PetrolPumpServiceImpl implements PetrolPumpService {

    private final PetrolPumpRepository petrolPumpRepository;

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> registerPetrolPump(PetrolPumpRequest request) {
        try {
            if (isValidData(request)){
                PetrolPump petrolPump = PetrolPump.builder()
                        .petrolPumpName(request.getPetrolPumpName())
                        .address(request.getAddress())
                        .city(request.getCity())
                        .state(request.getState())
                        .zipCode(request.getZipCode())
                        .OMC(request.getOMC())
                        .companyEmail(request.getCompanyEmail())
                        .userId(request.getUserId())
                        .OMC(request.getOMC())
                        .build();

                PetrolPump savePetrolPump = petrolPumpRepository.save(petrolPump);
                return Map.of(EfuelConstants.MESSAGE, "Petrol pump registered successfully");
            }else {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

        }catch (Exception e){
            log.error("Error on registering petrol pump: {}", e.getMessage());
            throw e;
        }
    }

    private static boolean isValidData(PetrolPumpRequest request){
        return request == null || request.getPetrolPumpName()== null || request.getCity() == null || request.getState() == null ||
                request.getAddress() == null || request.getZipCode() == null || request.getOMC() == null || request.getCompanyEmail() == null ||
                request.getUserId() == null;
    }
}
