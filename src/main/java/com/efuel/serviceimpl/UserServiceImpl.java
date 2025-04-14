package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.AddUserInput;
import com.efuel.input.DispensingUnitInput;
import com.efuel.input.NozzleInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.DispensingUnitResponse;
import com.efuel.response.EmployeeResponse;
import com.efuel.response.MultipleImageResponse;
import com.efuel.response.NozzleResponse;
import com.efuel.service.UserService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    @Value("${shift.upload.path}")
    private String imagePath;

    private final RetrieveImageHelper retrieveImageHelper;
    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PetrolPumpEmployeeRepository petrolPumpEmployeeRepository;
    private final PetrolPumpRepository petrolPumpRepository;
    private final DispensingUnitRepository dispensingUnitRepository;
    private final NozzleRepository nozzleRepository;
    private final UploadImageHelper uploadImageHelper;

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

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> addDispensingUnit(String dispensingUnitData, List<MultipartFile> files) throws Exception {
       try {
           if (dispensingUnitData ==  null || files == null){
               throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
           }
           DispensingUnitInput input = EfuelUtil.convertToJson(dispensingUnitData, DispensingUnitInput.class);
           System.err.println(input);
           if (input == null){
               throw new RuntimeException("parsing error");
           }
           MultipleImageResponse response = uploadImageHelper.uploadImages(files);
           DispensingUnit newDispensingUnit = new DispensingUnit();
           newDispensingUnit.setUnitSerialNo(input.getDispensingUnitSerialNo());
           newDispensingUnit.setPetrolPumpId(input.getPetrolPumpId());
           newDispensingUnit.setDispensingUnitImage(response.getFileNames().get(0));
           DispensingUnit saveDispensingUnit = dispensingUnitRepository.save(newDispensingUnit);
           List<Nozzle> nozzles = new ArrayList<>();
           for(NozzleInput nozzleInput : input.getNozzleInputs()){
               Nozzle nozzle = new Nozzle();
               nozzle.setDispensingUnitId(saveDispensingUnit.getId());
               nozzle.setNozzleNumber(nozzleInput.getNozzleNumber());
               nozzle.setFuelType(nozzleInput.getFuelType());
               nozzles.add(nozzle);
           }
           List<Nozzle> saveNozzle = nozzleRepository.saveAll(nozzles);
           return Map.of(EfuelConstants.MESSAGE,"Dispensing unit added successfully.");
       }catch (Exception e){
           log.error("Error on adding dispensing unit: {}", e.getMessage());
           throw e;
       }
    }

    @Override
    public Map<String, Object> getAllDispensingUnit(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<Object[]> rows = dispensingUnitRepository.findDispensingUnitWithNozzles(petrolPumpId);
            if (rows.isEmpty()) {
                throw new RuntimeException("No Dispensing unit data available, please add to see.");
            }

            Map<Integer, DispensingUnitResponse> unitMap = new LinkedHashMap<>();

            for (Object[] row : rows) {
                Integer unitId = (Integer) row[0];
                String unitSerialNo = (String) row[1];
                String unitImage = (String) row[2];

                Integer nozzleId = (Integer) row[3];
                Integer nozzleNumber = (Integer) row[4];
                String fuelType = (String) row[5];

                DispensingUnitResponse response = unitMap.computeIfAbsent(unitId, id -> {
                    String base64Image = null;
                    try {
                        String filePath = imagePath + "/" + unitImage;
                        byte[] imageBytes = retrieveImageHelper.getDecryptedImage(filePath);
                        base64Image = Base64.getEncoder().encodeToString(imageBytes);
                    } catch (Exception e) {
                        log.error("Error decoding image for file {}: {}", unitImage, e.getMessage());
                    }

                    return new DispensingUnitResponse(id, unitSerialNo, base64Image, new ArrayList<>());
                });

                if (nozzleId != null) {
                    response.getNozzleResponses().add(new NozzleResponse(nozzleId, nozzleNumber, fuelType));
                }
            }

            return Map.of(
                    EfuelConstants.MESSAGE, "All dispensing unit data",
                    EfuelConstants.DISPENSING_UNIT, new ArrayList<>(unitMap.values()),
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );

        } catch (Exception e) {
            log.error("Error on getting dispensing unit data: {}", e.getMessage());
            throw e;
        }
    }



}
