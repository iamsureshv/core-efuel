package com.efuel.service;

import com.efuel.input.AddUserInput;
import com.efuel.model.User;
import org.springframework.stereotype.Service;

@Service
public interface UserService {

    User createUser(AddUserInput request);
}
