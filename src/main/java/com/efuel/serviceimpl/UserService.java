package com.efuel.serviceimpl;

import com.efuel.input.AddUserInput;
import com.efuel.model.User;
import org.springframework.stereotype.Service;

import java.util.Map;

@Service
public interface UserService {

    User createUser(AddUserInput request);

    Map<String, Object> getAllEmployee(Integer petrolPumpId);
}
