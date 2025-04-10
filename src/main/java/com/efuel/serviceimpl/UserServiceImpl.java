package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.AddUserInput;
import com.efuel.model.*;
import com.efuel.repository.PetrolPumpEmployeeRepository;
import com.efuel.repository.PetrolPumpRepository;
import com.efuel.repository.RoleRepository;
import com.efuel.repository.UserRepository;
import com.efuel.response.EmployeeResponse;
import com.efuel.service.UserService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {
    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PetrolPumpEmployeeRepository petrolPumpEmployeeRepository;
    private final PetrolPumpRepository petrolPumpRepository;

    @Transactional(rollbackOn = Exception.class)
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
        PetrolPump petrolPump = petrolPumpRepository.findById(request.getPetrolPumpId()).orElseThrow( () -> new RuntimeException("Petrol pump not found"));
        PetrolPumpEmployee petrolPumpEmployee = PetrolPumpEmployee.builder()
                .petrolPumpId(request.getPetrolPumpId())
                .employeeId(savedUser.getId()).build();
        petrolPumpEmployeeRepository.save(petrolPumpEmployee);
        log.info("User created with ID: " + savedUser.getId());
        return savedUser;
    }

    @Override
    public Map<String, Object> getAllEmployee(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<Object[]> rawData = userRepository.getRawEmployeeData(petrolPumpId);

            if (CollectionUtils.isEmpty(rawData)) {
                throw new RuntimeException("Employee not found");
            }

            List<EmployeeResponse> employeeResponses = rawData.stream().map(obj -> {
                return new EmployeeResponse(
                        obj[0] != null ? (Integer) obj[0] : null,              // id
                        obj[1] != null ? obj[1].toString() : null,            // emailId
                        obj[2] != null ? obj[2].toString() : null,            // fullName
                        obj[3] != null ? obj[3].toString() : null,            // mobile
                        obj[4] != null ? obj[4].toString() : null,            // companyName
                        obj[5] != null ? obj[5].toString() : null,            // address
                        obj[6] != null ? obj[6].toString() : null,            // profilePicture
                        obj[7] != null ? obj[7].toString() : null,            // gender
                        obj[8] != null ? obj[8].toString() : null,            // status
                        obj[9] != null ? obj[9].toString() : null             // roleName (enum stored as string)
                );
            }).toList();

            return Map.of(
                    EfuelConstants.MESSAGE, "All employee list",
                    "Employee_list", employeeResponses
            );

        } catch (Exception e) {
            log.error("Error in fetching employee details: {}", e.getMessage(), e);
            throw e;
        }
    }



}
