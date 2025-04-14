package com.efuel.service;

import com.efuel.input.AddUserInput;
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

    Map<String, Object> addDispensingUnit(String dispensingUnitData, List<MultipartFile> file) throws Exception;

    Map<String, Object> getAllDispensingUnit(Integer petrolPumpId);
}
