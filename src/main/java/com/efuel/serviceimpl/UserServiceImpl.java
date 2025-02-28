package com.efuel.serviceimpl;

import com.efuel.input.AddUserInput;
import com.efuel.model.Role;
import com.efuel.model.Roles;
import com.efuel.model.User;
import com.efuel.repository.RoleRepository;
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
   private final RoleRepository roleRepository;

    @Override
    public User createUser(AddUserInput request) {
        Roles userRole;
        try {
            userRole = Roles.valueOf(request.getRole().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new RuntimeException("Invalid role: " + request.getRole());
        }
        Role role = roleRepository.findByRoleName(userRole);
        if (role == null) {
            role = new Role();
            role.setRoleName(userRole);
            role.setIsActive(true);
            role = roleRepository.save(role);
        }
        User user = new User();
        user.setFullName(request.getFullName());
        user.setEmailId(request.getEmailId());
        user.setMobile(request.getMobilNo());
        user.setRole(role);
        user.setCompanyName(request.getCompanyName());
        User savedUser = userRepository.save(user);
        log.info("User created with ID: " + savedUser.getId());
        return savedUser;
    }


}
