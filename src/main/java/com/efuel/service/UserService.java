package com.efuel.service;

import com.efuel.input.AddUserInput;
import com.efuel.input.DispensingUnitInput;
import com.efuel.model.User;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

@Service
public interface UserService {

    User createUser(AddUserInput request);

    Map<String, Object> getAllEmployee(Integer petrolPumpId);

    Map<String, Object> addDispensingUnit(String dispensingUnitData, MultipartFile file) throws Exception;

    Map<String, Object> getAllDispensingUnit(Integer petrolPumpId);

    Map<String, Object> deleteDispensingUnit(Integer dispensingUnitId);

    Map<String, Object> updateDispensingUnit(String dispensingUnitInputData, MultipartFile file) throws Exception;

    Map<String,Object> uploadCertificate(String certificateData, List<MultipartFile> files) throws Exception;

    Map<String,Object> updatedCertificate(String certificateData, List<MultipartFile> files) throws Exception;

    Map<String,Object> deleteCertificate(Integer certificateId) throws Exception;

    Map<String,Object> getAllCertificate(Integer petrolPumpId) throws Exception;


}
