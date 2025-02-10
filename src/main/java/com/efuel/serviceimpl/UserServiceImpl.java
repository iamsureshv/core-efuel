package com.efuel.serviceimpl;

import com.efuel.input.AddUserInput;
import com.efuel.model.User;
import com.efuel.repository.UserRepository;
import com.efuel.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {
   private final UserRepository userRepository;


    @Override
    public User createUser(AddUserInput request) {
        return null;
    }
}
