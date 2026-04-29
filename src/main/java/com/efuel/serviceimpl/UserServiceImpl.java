package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.*;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.UserService;
import com.efuel.util.EfuelUtil;
import com.efuel.util.PasswordGenerator;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.function.Consumer;
import java.util.stream.Collectors;
import static com.efuel.model.PetrolPumpEmployee.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {
    private final SalesCalculationRepository salesCalculationRepository;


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
    private final CreditRepository creditRepository;
    private final CertificateRepository certificateRepository;
    private final ComplianceRepository complianceRepository;
    private final SaleRepository saleRepository;
    private final DensityDetailsRepository densityDetailsRepository;
    private final AnnouncementRepository announcementRepository;
    private final PasswordEncoder passwordEncoder;
    private final MailHelper mailHelper;
    private final AttendanceDetailsRepository attendanceDetailsRepository;
    private final TransactionTypeRepository transactionTypeRepository;
    private final AdminApprovalsRepository adminApprovalsRepository;
    private final CustomerRepository customerRepository;
    private final SubscriptionDetailsRepository subscriptionDetailsRepository;
    private final NotificationDetailsRepository notificationDetailsRepository;
    private final UserNoticeMappingRepository userNoticeMappingRepository;
    private final SuperAdminSubscriptionApprovalRepository superAdminSubscriptionApprovalRepository;
    private final DensityRegisterNotificationSettingRepository densityRegisterNotificationSettingRepository;
    private final VehicleDetailsTableRepository vehicleDetailsTableRepository;
    private final SaleCalculationRepository saleCalculationRepository;
    private final NozzleReadingRepository nozzleReadingRepository;

    private final Map<String, Object> storedOpt = new HashMap<>();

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
        PetrolPump petrolPump = petrolPumpRepository.findById(request.getPetrolPumpId()).orElseThrow(() -> new RuntimeException("Petrol pump not found"));
        PetrolPumpEmployee petrolPumpEmployee = builder()
                .petrolPumpId(request.getPetrolPumpId())
                .employeeId(savedUser.getId()).build();
        petrolPumpEmployeeRepository.save(petrolPumpEmployee);
        log.info("User created with ID: " + savedUser.getId());
        return savedUser;
    }

    @Override
    public Map<String, Object> getAllEmployee(Integer petrolPumpId) throws Exception {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<EmployeeResponse> responses = userRepository.getAllEmployeeByPetrolPumpId(petrolPumpId);
            if (CollectionUtils.isNotEmpty(responses)) {
                for (EmployeeResponse employeeResponse : responses) {
                    System.err.println(employeeResponse.getProfilePicture());
                    employeeResponse.setBase64Image(null);
                }
                return Map.of(EfuelConstants.MESSAGE, "All employee list", "employee_list", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "All employee list", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error in fetching employee details: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> addDispensingUnit(String dispensingUnitData, MultipartFile file) throws Exception {
        try {
            if (dispensingUnitData == null || file == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            // Convert input JSON to DispensingUnitInput object
            DispensingUnitInput input = EfuelUtil.convertToJson(dispensingUnitData, DispensingUnitInput.class);
            if (input == null) {
                throw new RuntimeException("Parsing error");
            }

            // Check if dispensing unit with the same serial number already exists for this petrol pump
            DispensingUnit oldDispensingUnit = dispensingUnitRepository.findByUnitSerialNoAndPetrolPumpId(
                    input.getDispensingUnitSerialNo(), input.getPetrolPumpId());
            if (oldDispensingUnit != null) {
                throw new RuntimeException("Dispensing unit with this serial number already exists for this petrol pump.");
            }

            // Validate nozzle inputs:
            // 1. No duplicate nozzle number with different fuel types
            // 2. No duplicate nozzle number even with same fuel type (nozzle number must be unique)
            Set<String> nozzleNumberSet = new HashSet<>();
            Map<Integer, String> nozzleNumberToFuelType = new HashMap<>();
            for (NozzleInput nozzleInput : input.getNozzleInputs()) {
                Integer nozzleNumber = nozzleInput.getNozzleNumber();
                String fuelType = nozzleInput.getFuelType();
            }

            // Create new DispensingUnit entity
            DispensingUnit newDispensingUnit = new DispensingUnit();
            newDispensingUnit.setUnitSerialNo(input.getDispensingUnitSerialNo());
            newDispensingUnit.setPetrolPumpId(input.getPetrolPumpId());
            newDispensingUnit.setDispensingUnitImage(
                    uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0)
            );
            newDispensingUnit.setStatus(EfuelConstants.STATUS_ACTIVE);

            // Save dispensing unit
            DispensingUnit saveDispensingUnit = dispensingUnitRepository.save(newDispensingUnit);

            // Create nozzle entities
            List<Nozzle> nozzles = new ArrayList<>();
            for (NozzleInput nozzleInput : input.getNozzleInputs()) {
                Nozzle nozzle = new Nozzle();
                nozzle.setDispensingUnitId(saveDispensingUnit.getId());
                nozzle.setNozzleNumber(nozzleInput.getNozzleNumber());
                nozzle.setFuelType(nozzleInput.getFuelType());
                nozzle.setTankNumber(nozzleInput.getTankNumber());
                nozzles.add(nozzle);
            }

            // Save all nozzles
            List<Nozzle> savedNozzle = nozzleRepository.saveAll(nozzles);

            SaleCalculation saleCalculation = saleCalculationRepository.findTopByPetrolPumpIdOrderByIdDesc(input.getPetrolPumpId());
            System.err.println("Sales calculation id: "+ saleCalculation.getId());


            // write logic for save in nozzlereading table

            // Map nozzle number → closingReading from input for quick lookup
            Map<Integer, Double> nozzleNumberToClosingReading = input.getNozzleInputs().stream()
                    .collect(Collectors.toMap(
                            NozzleInput::getNozzleNumber,
                            ni -> ni.getClosingReading() != null ? ni.getClosingReading() : 0.0
                    ));

//            String yesterday = LocalDateTime.now()
//                    .minusDays(1)
//                    .format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"));

            List<NozzleReading> nozzleReadings = savedNozzle.stream()
                    .map(nozzle -> {
                        Double currentMeterReading = nozzleNumberToClosingReading
                                .getOrDefault(nozzle.getNozzleNumber(), 0.0);

                        return NozzleReading.builder()
                                .nozzleId(nozzle.getId())
                                .openingReading(currentMeterReading)   // meter reading at time of installation
                                .closingReading(currentMeterReading)   // same — no sale has happened yet
                                .saleVolume(0.0)
                                .saleAmount(0.0)
                                .cumulativeVolume(0.0)
                                .date(saleCalculation != null ? saleCalculation.getStoredDate() : null)
                                .salesCalculationId(saleCalculation != null ? saleCalculation.getId() : null)
                                .build();
                    })
                    .collect(Collectors.toList());

            List<NozzleReading> savedNozzleReadings = nozzleReadingRepository.saveAll(nozzleReadings);

            return Map.of(EfuelConstants.MESSAGE, "Dispensing unit added successfully.");
        } catch (Exception e) {
            log.error("Error on adding dispensing unit: {}", e.getMessage());
            throw e;
        }
    }

//@Override
//public Map<String, Object> getAllDispensingUnit(Integer petrolPumpId) {
//    if (petrolPumpId == null) {
//        throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//    }
//
//    List<DispensingUnit> units = dispensingUnitRepository.findByPetrolPumpIdWithNozzles(petrolPumpId);
//
//    if (units.isEmpty()) {
//        throw new RuntimeException("No Dispensing unit data available, please add to see.");
//    }
//
//    List<DispensingUnitResponse> responses = units.stream()
//            .map(du -> {
//                try {
//                    return new DispensingUnitResponse(
//                            du.getId(),
//                            du.getUnitSerialNo(),
//                            null,
//                            du.getDispensingUnitImage(), // or extract just file name if needed
//                            du.getNozzles().stream()
//                                    .map(n -> new NozzleResponse(
//                                            n.getId(),
//                                            n.getNozzleNumber(),
//                                            n.getFuelType(),
//                                            n.getTankNumber()
//                                    ))
//                                    .toList()
//                    );
//                } catch (Exception e) {
//                    throw new RuntimeException(e);
//                }
//            })
//            .toList();
//
//    return Map.of(
//            EfuelConstants.MESSAGE, "All dispensing unit data",
//            EfuelConstants.DISPENSING_UNIT, responses,
//            EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
//    );
//}
//

    @Override
    public Map<String, Object> getAllDispensingUnit(Integer petrolPumpId) {
        if (petrolPumpId == null) {
            throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
        }

        List<DispensingUnit> units = dispensingUnitRepository.findByPetrolPumpIdWithNozzles(petrolPumpId);
        if (units.isEmpty()) {
            throw new RuntimeException("No Dispensing unit data available, please add to see.");
        }

        // Collect all nozzle IDs across all dispensing units in one shot
        List<Integer> allNozzleIds = units.stream()
                .flatMap(du -> du.getNozzles().stream())
                .map(Nozzle::getId)
                .toList();

        // Fetch latest reading per nozzle — single DB call instead of N calls
        Map<Integer, NozzleReading> latestReadingByNozzleId = nozzleReadingRepository
                .findLatestReadingsByNozzleIds(allNozzleIds)
                .stream()
                .collect(Collectors.toMap(NozzleReading::getNozzleId, nr -> nr));

        List<DispensingUnitResponse> responses = units.stream()
                .map(du -> {
                    List<NozzleResponse> nozzleResponses = du.getNozzles().stream()
                            .map(n -> {
                                NozzleReading latestReading = latestReadingByNozzleId.get(n.getId());
                                return new NozzleResponse(
                                        n.getId(),
                                        n.getNozzleNumber(),
                                        n.getFuelType(),
                                        n.getTankNumber(),
                                        latestReading != null
                                                ? latestReading.getClosingReading().intValue()
                                                : null,
                                        latestReading != null
                                                ? latestReading.getId()
                                                : null
                                );
                            })
                            .toList();

                    return new DispensingUnitResponse(
                            du.getId(),
                            du.getUnitSerialNo(),
                            null,
                            du.getDispensingUnitImage(),
                            nozzleResponses
                    );
                })
                .toList();

        return Map.of(
                EfuelConstants.MESSAGE, "All dispensing unit data",
                EfuelConstants.DISPENSING_UNIT, responses,
                EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
        );
    }

    @Override
    public Map<String, Object> deleteDispensingUnit(Integer dispensingUnitId) {
        try {
            if (dispensingUnitId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            DispensingUnit dispensingUnit = dispensingUnitRepository.findById(dispensingUnitId).orElseThrow(() -> new RuntimeException("Dispensing unit not found"));
            dispensingUnit.setStatus(EfuelConstants.STATUS_INACTIVE);
            dispensingUnitRepository.save(dispensingUnit);
            return Map.of(EfuelConstants.MESSAGE, "Dispensing unit deleted successfully", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        } catch (Exception e) {
            log.error("Error on deleting dispensing unit data: {}", e.getMessage());
            throw e;
        }
    }

//    @Override
//    public Map<String, Object> updateDispensingUnit(String dispensingUnitInputData, MultipartFile file) throws Exception {
//        try {
//            if (dispensingUnitInputData == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//            DispensingUnitInput dispensingUnitInput = EfuelUtil.convertToJson(dispensingUnitInputData, DispensingUnitInput.class);
//            if (dispensingUnitInput == null) {
//                throw new RuntimeException("Parsing error");
//            }
//
//            if (dispensingUnitInput.getId() == null) {
//                throw new RuntimeException("Please provide dispensing unit ID for update");
//            }
//
//            DispensingUnit dispensingUnit = dispensingUnitRepository.findById(dispensingUnitInput.getId())
//                    .orElseThrow(() -> new RuntimeException("Dispensing unit not found"));
//
//            Optional.ofNullable(dispensingUnitInput.getDispensingUnitSerialNo()).ifPresent(dispensingUnit::setUnitSerialNo);
//
//            if (file != null && !file.isEmpty()) {
//                String image = uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0);
//                dispensingUnit.setDispensingUnitImage(image);
//            }
//            List<Nozzle> existingNozzles = nozzleRepository.findByDispensingUnitId(dispensingUnit.getId());
//            Map<Integer, Nozzle> existingNozzleMap = existingNozzles.stream()
//                    .filter(n -> n.getId() != null)
//                    .collect(Collectors.toMap(Nozzle::getId, nozzle -> nozzle));
//            List<Nozzle> finalNozzles = new ArrayList<>();
//            for (NozzleInput input : dispensingUnitInput.getNozzleInputs()) {
//                Nozzle nozzle;
//
//                if (input.getNozzleId() != null && existingNozzleMap.containsKey(input.getNozzleId())) {
//                    // Update existing nozzle
//                    nozzle = existingNozzleMap.remove(input.getNozzleId());
//                } else {
//                    nozzle = new Nozzle();
//                }
//
//                nozzle.setNozzleNumber(input.getNozzleNumber());
//                nozzle.setFuelType(input.getFuelType());
//                nozzle.setDispensingUnitId(dispensingUnit.getId());
//                nozzle.setTankNumber(input.getTankNumber());
//                finalNozzles.add(nozzle);
//            }
//
////            dispensingUnit.setNozzle(finalNozzles);
//            dispensingUnitRepository.save(dispensingUnit);
//
//            return Map.of("status", "success", "message", "Dispensing unit updated successfully");
//
//        } catch (Exception e) {
//            log.error("Error on updating dispensing unit data: {}", e.getMessage());
//            throw e;
//        }
//    }


@Transactional(rollbackOn = Exception.class)
@Override
public Map<String, Object> updateDispensingUnit(String dispensingUnitInputData, MultipartFile file) throws Exception {
    try {
        if (dispensingUnitInputData == null) {
            throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
        }

        DispensingUnitInput dispensingUnitInput = EfuelUtil.convertToJson(dispensingUnitInputData, DispensingUnitInput.class);
        if (dispensingUnitInput == null) {
            throw new RuntimeException("Parsing error");
        }

        if (dispensingUnitInput.getId() == null) {
            throw new RuntimeException("Please provide dispensing unit ID for update");
        }

        DispensingUnit dispensingUnit = dispensingUnitRepository.findById(dispensingUnitInput.getId())
                .orElseThrow(() -> new RuntimeException("Dispensing unit not found"));

        Optional.ofNullable(dispensingUnitInput.getDispensingUnitSerialNo())
                .ifPresent(dispensingUnit::setUnitSerialNo);

        if (file != null && !file.isEmpty()) {
            String image = uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0);
            dispensingUnit.setDispensingUnitImage(image);
        }

        // ── Nozzle update ──────────────────────────────────────────────────────
        List<Nozzle> existingNozzles = nozzleRepository.findByDispensingUnitId(dispensingUnit.getId());
        Map<Integer, Nozzle> existingNozzleMap = existingNozzles.stream()
                .filter(n -> n.getId() != null)
                .collect(Collectors.toMap(Nozzle::getId, nozzle -> nozzle));

        List<Nozzle> finalNozzles = new ArrayList<>();

        for (NozzleInput input : dispensingUnitInput.getNozzleInputs()) {
            Nozzle nozzle;

            if (input.getNozzleId() != null && existingNozzleMap.containsKey(input.getNozzleId())) {
                // Update existing nozzle
                nozzle = existingNozzleMap.remove(input.getNozzleId());
            } else {
                // New nozzle
                nozzle = new Nozzle();
            }

            nozzle.setNozzleNumber(input.getNozzleNumber());
            nozzle.setFuelType(input.getFuelType());
            nozzle.setDispensingUnitId(dispensingUnit.getId());
            nozzle.setTankNumber(input.getTankNumber());
            finalNozzles.add(nozzle);
        }

        // Save dispensing unit and nozzles
        dispensingUnitRepository.save(dispensingUnit);
        List<Nozzle> savedNozzles = nozzleRepository.saveAll(finalNozzles);

        // ── NozzleReading update (only if closingReading is provided) ──────────
        List<Integer> nozzleIdsWithReading = dispensingUnitInput.getNozzleInputs().stream()
                .filter(ni -> ni.getNozzleId() != null && ni.getClosingReading() != null)
                .map(NozzleInput::getNozzleId)
                .toList();

        if (!nozzleIdsWithReading.isEmpty()) {

            // Map of nozzleId → closingReading from input
            Map<Integer, Double> nozzleIdToClosingReading = dispensingUnitInput.getNozzleInputs().stream()
                    .filter(ni -> ni.getNozzleId() != null && ni.getClosingReading() != null)
                    .collect(Collectors.toMap(NozzleInput::getNozzleId, NozzleInput::getClosingReading));

            // Fetch latest NozzleReading per nozzleId — single DB call
            List<NozzleReading> latestReadings = nozzleReadingRepository
                    .findLatestReadingsByNozzleIds(nozzleIdsWithReading);

            // In case query returns multiple rows per nozzle, keep the one with highest id
            Map<Integer, NozzleReading> latestReadingByNozzleId = latestReadings.stream()
                    .collect(Collectors.toMap(
                            NozzleReading::getNozzleId,
                            nr -> nr,
                            (existing, replacement) ->
                                    existing.getId() > replacement.getId() ? existing : replacement
                    ));

            List<NozzleReading> readingsToSave = new ArrayList<>();

            for (Map.Entry<Integer, Double> entry : nozzleIdToClosingReading.entrySet()) {
                Integer nozzleId = entry.getKey();
                Double newClosingReading = entry.getValue();

                NozzleReading latestReading = latestReadingByNozzleId.get(nozzleId);

                if (latestReading != null) {
                    // Update existing latest reading
                    latestReading.setClosingReading(newClosingReading);
                    latestReading.setSaleVolume(
                            newClosingReading - latestReading.getOpeningReading()
                    );
                    readingsToSave.add(latestReading);
                } else {
                    // No reading exists yet — create a seed record
                    NozzleReading newReading = NozzleReading.builder()
                            .nozzleId(nozzleId)
                            .openingReading(newClosingReading)
                            .closingReading(newClosingReading)
                            .saleVolume(0.0)
                            .saleAmount(0.0)
                            .cumulativeVolume(0.0)
                            .date(LocalDate.now().format(DateTimeFormatter.ofPattern("dd-MM-yyyy")))
                            .build();
                    readingsToSave.add(newReading);
                }
            }

            System.err.println("Size="+ readingsToSave.size());

            if (!readingsToSave.isEmpty()) {
                nozzleReadingRepository.saveAll(readingsToSave);
            }
        }

        return Map.of("status", "success", "message", "Dispensing unit updated successfully");

    } catch (Exception e) {
        log.error("Error on updating dispensing unit data: {}", e.getMessage());
        throw e;
    }
}

    @Override
    public Map<String, Object> uploadCertificate(String certificateData, List<MultipartFile> files) throws Exception {
        try {
            CertificateInput certificateInput = EfuelUtil.convertToJson(certificateData, CertificateInput.class);
            if (isInValidCertificateInput(files, certificateInput)) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Certificate oldCertificate = certificateRepository.findByCertificateNameAndPetrolPumpId(certificateInput.getCertificateName(), certificateInput.getPetrolPumpId());
            List<String> certificatePdfList = uploadImageHelper.uploadImages(files).getFileNames();
            StringBuilder file = new StringBuilder();
            for (int i = 0; i < certificatePdfList.size(); i++) {
                file.append(certificatePdfList.get(i));

                if (i < certificatePdfList.size() - 1) {
                    file.append(",");
                }
            }
            if (oldCertificate != null){
                oldCertificate.setCertificateName(certificateInput.getCertificateName());
                oldCertificate.setExpireDate(certificateInput.getExpireDate());
                oldCertificate.setCertificatePdf(file.toString());
                certificateRepository.save(oldCertificate);
                return Map.of(EfuelConstants.MESSAGE, "Certificate updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }

            Certificate certificate = Certificate.builder()
                    .certificateName(certificateInput.getCertificateName())
                    .expireDate(certificateInput.getExpireDate())
                    .certificatePdf(file.toString())
                    .petrolPumpId(certificateInput.getPetrolPumpId()).build();

            certificateRepository.save(certificate);
            return Map.of(EfuelConstants.MESSAGE, "Certificate uploaded successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on uploading certificate: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> updatedCertificate(String certificateData, List<MultipartFile> files) throws Exception {
        try {
            CertificateInput certificateInput = EfuelUtil.convertToJson(certificateData, CertificateInput.class);
            if (certificateInput == null || certificateInput.getId() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Certificate certificate = certificateRepository.findById(certificateInput.getId()).orElseThrow(() -> new RuntimeException(EfuelConstants.CERTIFICATE_NOT_FOUNND));
            Certificate oldCertificate = certificateRepository.findByCertificateNameAndPetrolPumpId(certificateInput.getCertificateName(), certificateInput.getPetrolPumpId());
            if (oldCertificate != null
                    && oldCertificate.getCertificateName().equals(certificateInput.getCertificateName())
                    && oldCertificate.getExpireDate().equals(certificateInput.getExpireDate())
                    && (files == null || files.isEmpty())) {

                return Map.of(
                        EfuelConstants.MESSAGE, "Certificate with this name already exists for this petrol pump. Please try with another name",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            }
            Optional.ofNullable(certificateInput.getCertificateName()).ifPresent(certificate::setCertificateName);
            Optional.ofNullable(certificateInput.getExpireDate()).ifPresent(certificate::setExpireDate);
            if (files != null && !files.isEmpty() && files.stream().anyMatch(file -> !file.isEmpty())) {
                List<String> uploadedFileNames = uploadImageHelper.uploadImages(files).getFileNames();

                StringBuilder filePaths = new StringBuilder();
                for (int i = 0; i < uploadedFileNames.size(); i++) {
                    filePaths.append(uploadedFileNames.get(i));
                    if (i < uploadedFileNames.size() - 1) {
                        filePaths.append(",");
                    }
                }

                certificate.setCertificatePdf(filePaths.toString());
            }

            certificateRepository.save(certificate);

            return Map.of(EfuelConstants.MESSAGE, "Certificate update successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on updating certificate: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> deleteCertificate(Integer certificateId) throws Exception {
        try {
            if (certificateId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Certificate certificate = certificateRepository.findById(certificateId).orElseThrow(() -> new RuntimeException(EfuelConstants.CERTIFICATE_NOT_FOUNND));
            //delete from file system
            if (certificate.getCertificatePdf() != null) {
                String fileName = certificate.getCertificatePdf();
                EfuelUtil.deleteImageFromFileSystem(imagePath + File.separator + fileName.trim());
            }
            certificateRepository.delete(certificate);
            return Map.of(EfuelConstants.MESSAGE, "Certificate deleted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on deleting certificate: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAllCertificate(Integer petrolPumpId) throws Exception {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<Certificate> certificates = certificateRepository.findByPetrolPumpId(petrolPumpId);
            if (CollectionUtils.isNotEmpty(certificates)) {

                List<CertificateResponse> responses = new ArrayList<>();

                for (Certificate certificate : certificates) {
                    List<ImageDetailsResponse> imageDetailsList = new ArrayList<>();

                    if (certificate.getCertificatePdf() != null) {
                        String[] fileNames = certificate.getCertificatePdf().split(",");

                        for (String fileName : fileNames) {
                            try {
                                ImageDetailsResponse imageDetails = new ImageDetailsResponse();
                                imageDetails.setCertificateImages(null);
                                imageDetails.setImageName(fileName.trim());
                                imageDetailsList.add(imageDetails);
                            } catch (Exception e) {
                                log.error("Failed to process file: {}", fileName, e);
                            }
                        }
                    }

                    CertificateResponse response = new CertificateResponse();
                    response.setId(certificate.getId());
                    response.setCertificateName(certificate.getCertificateName());
                    response.setExpireDate(certificate.getExpireDate());
                    response.setImageDetails(imageDetailsList);

                    responses.add(response);
                }

                return Map.of(
                        EfuelConstants.MESSAGE, "Certificates fetched successfully",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS,
                        "certificate_data", responses
                );
            } else {
                return Map.of(EfuelConstants.MESSAGE, EfuelConstants.CERTIFICATE_NOT_FOUNND, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }

        } catch (Exception e) {
            log.error("Error on fetching Certificate: {}", e.getMessage());
            throw e;
        }
    }


    @Override
    public Map<String, Object> addDailyCompliance(String dailyComplianceData, MultipartFile file) throws Exception {
        try {
            DailyComplianceInput dailyComplianceInput = EfuelUtil.convertToJson(dailyComplianceData, DailyComplianceInput.class);
            if (dailyComplianceInput == null || dailyComplianceInput.getPetrolPumpId() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            String currentTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10);
            Compliance oldCompliance = complianceRepository.findByComplianceDateAndPetrolPumpId(currentTime, dailyComplianceInput.getPetrolPumpId());
            if (oldCompliance != null){
                return Map.of(EfuelConstants.MESSAGE, "You already added compliance for this date", EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            }
            Compliance compliance = Compliance.builder()
                    .petrolPumpId(dailyComplianceInput.getPetrolPumpId())
                    .complianceDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
                    .toiletMaintenance(uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0))
                    .build();
            complianceRepository.save(compliance);
            return Map.of(EfuelConstants.MESSAGE, "Compliance created successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on creating Compliance: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAllComplianceDats(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Set<String> dates = complianceRepository.findDatesByPetrolPumpId(petrolPumpId);
            if (dates.isEmpty()) {
                return Map.of(EfuelConstants.MESSAGE, "No date data available", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "all date details", "date_list", EfuelUtil.buildMonthDateList(dates), EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on fetching compliance dates: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> editDailyCompliance(String dailyComplianceInputData, MultipartFile file) throws Exception {
        try {
            DailyComplianceInput dailyComplianceInput = EfuelUtil.convertToJson(dailyComplianceInputData, DailyComplianceInput.class);
            if (dailyComplianceInput == null || dailyComplianceInput.getId() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Compliance compliance = complianceRepository.findById(dailyComplianceInput.getId()).orElse(null);
            if (compliance != null) {
                if (file != null && !file.isEmpty()) {

                    String existingImagePath = compliance.getToiletMaintenance();
                    System.err.println(existingImagePath);
                    if (existingImagePath != null && !existingImagePath.isEmpty()) {
                        EfuelUtil.deleteImageFromFileSystem(imagePath + File.separator + existingImagePath);
                    }
                    compliance.setToiletMaintenance(uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0));
                    complianceRepository.save(compliance);
                    return Map.of(EfuelConstants.MESSAGE, "Compliance updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

                }
            }

            return Map.of(EfuelConstants.MESSAGE, "No compliance foud", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on updating compliance dates: {}", e.getMessage());
            throw e;
        }
    }

    public Map<String, Object> getComplianceDetailsByDate(String date, Integer petrolPumpId) {
        try {
            Compliance compliance = complianceRepository.findByComplianceDateAndPetrolPumpId(date, petrolPumpId);
            List<Sale> sales = saleRepository.findBySaleDate(date);

            DateTimeFormatter uiFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            DateTimeFormatter dbFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            String dbDate = LocalDate.parse(date, uiFormatter).format(dbFormatter);

            List<DensityDetails> densities = densityDetailsRepository.findByStoreDate(dbDate);

            ComplianceResponse response = new ComplianceResponse();
            response.setId(compliance.getId());
            response.setDate(dbDate);

            if (compliance.getToiletMaintenance() != null && !compliance.getToiletMaintenance().isEmpty()) {
                response.setToiletMaintannce(
                        new ComplianceResponse.ImageDto(
                                compliance.getToiletMaintenance(),
                                null
                        )
                );
            }

            response.setDailySalesReport(
                    sales.stream()
                            .map(Sale::getDailySalesReport)
                            .filter(image -> image != null && !image.isEmpty())
                            .map(image -> {
                                try {
                                    return new ComplianceResponse.ImageDto(
                                            image,
                                            null
                                    );
                                } catch (Exception e) {
                                    return null; // skip problematic images
                                }
                            })
                            .filter(Objects::nonNull)
                            .collect(Collectors.toList())
            );

            // Density Register Images
            response.setDensityRegister(
                    densities.stream()
                            .map(DensityDetails::getImage)
                            .filter(image -> image != null && !image.isEmpty())
                            .map(image -> {
                                try {
                                    return new ComplianceResponse.ImageDto(
                                            image,
                                            null
                                    );
                                } catch (Exception e) {
                                    return null; // skip problematic images
                                }
                            })
                            .filter(Objects::nonNull)
                            .collect(Collectors.toList())
            );

            return Map.of("compliance_list", response);

        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }


    @Override
    public Map<String, Object> createAnnouncement(AnnouncementInput announcementInput) {
        try {
            if (announcementInput == null || announcementInput.getDescription() == null || announcementInput.getPetrolPumpId() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Announcement announcement = Announcement.builder()
                    .description(announcementInput.getDescription())
                    .petrolPumpId(announcementInput.getPetrolPumpId())
                    .userId(announcementInput.getUserId())
                    .build();
            announcementRepository.save(announcement);
            sendAnnouncementNotification( announcementInput.getPetrolPumpId(),announcementInput.getDescription(),announcementInput.getUserId() );
            return Map.of(EfuelConstants.MESSAGE, "Announcement created successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on creating announcement for staff {}", e.getMessage());
            throw e;
        }
    }

    public void sendAnnouncementNotification(Integer petrolPumpId, String message, Integer senderUserId) {
        try {
            List<User> recipients = userRepository.findUsersByPetrolPumpId(petrolPumpId,senderUserId);

            if (recipients.isEmpty()) {
                log.warn("No users found to send announcement for pump ID: {}", petrolPumpId);
                return;
            }
            NotificationDetails notification = new NotificationDetails();
            notification.setTitle("New Announcement");
            notification.setSubject(message);
            notification.setNotificationType("ANNOUNCEMENT");
            notification.setStatus("Pending");
            notification.setPetrolPumpId(petrolPumpId);
            notification = notificationDetailsRepository.save(notification);

            List<UserNoticeMapping> mappings = new ArrayList<>();
            List<String> deviceTokens = new ArrayList<>();

            for (User user : recipients) {
                if (user.getId().equals(senderUserId)) continue;

                UserNoticeMapping mapping = new UserNoticeMapping();
                mapping.setSenderId(senderUserId);
                mapping.setReceiverId(user.getId());
                mapping.setNotificationId(notification.getId());
                mapping.setIsRead(false);
                mappings.add(mapping);

                if (user.getDeviceId() != null && !user.getDeviceId().isEmpty()) {
                    deviceTokens.add(user.getDeviceId());
                }
            }

            userNoticeMappingRepository.saveAll(mappings);

            if (!deviceTokens.isEmpty()) {
                NotificationRequestNew request = new NotificationRequestNew();
                request.setTitle("New Announcement");
                request.setBody(message);
                request.setDeviceTokens(deviceTokens);

                String result = PushNotificationService.sendNotificationToMultipleDevices(request);
                log.info("Push notification sent. Result: {}", result);
            } else {
                log.warn("No device tokens available to send push notification.");
            }

            log.info("Announcement notification sent to {} users for pump ID {}", mappings.size(), petrolPumpId);

        } catch (Exception e) {
            log.error("Failed to send announcement notification: {}", e.getMessage(), e);
        }
    }


    @Override
    public Map<String, Object> getAdminProfileDetails(Integer userId, Integer petrolPumpId) throws Exception {
        try {
            if (userId == null || petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            User user = userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not fount"));
            PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId).orElseThrow(() -> new RuntimeException("Petrol Pump Not found"));
            SubscriptionDetails subscriptionDetails = subscriptionDetailsRepository.findByPetrolPumpId(petrolPumpId).orElse(null);
            ProfileResponse profileResponse = new ProfileResponse();
            profileResponse.setUserId(user.getId());
            profileResponse.setFullName(user.getFullName());
            profileResponse.setMobileNo(user.getMobile());
            profileResponse.setEmail(user.getEmailId());
            profileResponse.setRole(user.getRole().getRoleName().toString());
            profileResponse.setBase64Image(user.getProfilePicture());
            profileResponse.setNotificationType(petrolPump.getNotificationType());
            PetrolPumpResponse petrolPumpResponse = new PetrolPumpResponse();
            petrolPumpResponse.setPetrolPumpAddress(petrolPump.getAddress());
            petrolPumpResponse.setPetrolPumpName(petrolPump.getPetrolPumpName());
            SubscriptionResponse subscriptionResponse = new SubscriptionResponse();
            if (subscriptionDetails != null) {
                subscriptionResponse.setSubscriptionType(subscriptionDetails.getSubscriptionType());
                subscriptionResponse.setSubscriptionStartDate(subscriptionDetails.getSubscriptionStartDate());
                subscriptionResponse.setSubscriptionEndDate(subscriptionDetails.getSubscriptionEndDate());
                subscriptionResponse.setStatus(subscriptionDetails.getStatus());
            }
            AdminProfileResponse adminProfileResponse = new AdminProfileResponse();
            adminProfileResponse.setProfileResponse(profileResponse);
            adminProfileResponse.setPetrolPumpResponse(petrolPumpResponse);
            adminProfileResponse.setSubscriptionResponse(subscriptionResponse);
            return Map.of(EfuelConstants.MESSAGE, "Admin And petroil pump and subscription details", "user_profile_response", adminProfileResponse, EfuelConstants.STATUS, EfuelConstants.SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting profile details: {}", e.getMessage());
            throw e;
        }
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> editAdminProfile(String userData, MultipartFile file) throws Exception {
        try {
            UserInput input = EfuelUtil.convertToJson(userData, UserInput.class);
            if (input == null || input.getUserId() == null || input.getPetrolPumpId() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            User user = userRepository.findById(input.getUserId()).orElseThrow(() -> new RuntimeException("User not found"));

            Optional.ofNullable(input.getMobile()).ifPresent(user::setMobile);
            Optional.ofNullable(input.getFullName()).ifPresent(user::setFullName);
            if (file != null && !file.isEmpty()) {
                user.setProfilePicture(uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0));
            }
            User saveUser = userRepository.save(user);

            if (input.getCompanyEmail() != null) {
                PetrolPump petrolPump = petrolPumpRepository.findById(input.getPetrolPumpId()).orElseThrow(() -> new RuntimeException("PetrolPump not found"));

                petrolPump.setCompanyEmail(input.getCompanyEmail());
                petrolPumpRepository.save(petrolPump);
            }

            return Map.of(EfuelConstants.MESSAGE, "Profile has been updated successfully", "updatedImageName", saveUser.getProfilePicture(),  EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on editing admin profile: {}", e.getMessage());
            throw e;
        }
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> addEmployee(String employeeData, MultipartFile profileImage, MultipartFile panImage, MultipartFile aadharImage, MultipartFile bankPassbookImage, MultipartFile policeVerificationImage) throws Exception {
        try {
            EmployeeInput input = EfuelUtil.convertToJson(employeeData, EmployeeInput.class);
            if (input != null) {
                User createdBy = userRepository.findById(input.getAdminId())
                        .orElseThrow(() -> new RuntimeException("User (Admin/Manager) not found"));

                Integer creatorRoleId = createdBy.getRole().getId();
                if (!(creatorRoleId == 1 || creatorRoleId == 3)) {
                    throw new RuntimeException("Unauthorized: Only Admin or Manager can add employees.");
                }


                if (userRepository.existsByMobile(input.getPhone())) {
                    throw new RuntimeException("Mobile number already exists. Please use a different number.");
                }



                String creatorEmail = createdBy.getEmailId();
                System.err.println(creatorEmail);

                final String password = "Welcome@123";
                User user = User.builder()
                        .mobile(input.getPhone())
                        .emailId(input.getEmailId())
                        .secondaryContact(input.getSecondaryPhone())
                        .designation(input.getDesignation())
                        .fullName(input.getFullName())
                        .bloodGroup(input.getBloodGroup())
                        .dateOfJoining(input.getDateOfJoin())
                        .profilePicture(
                                profileImage != null && !profileImage.isEmpty()
                                        ? uploadImageHelper.uploadImages(List.of(profileImage)).getFileNames().get(0)
                                        : null
                        )
                        .panCardNo(input.getPanCardInput().getPanNo())
                        .panCardDoc(
                                panImage != null && !panImage.isEmpty()
                                        ? uploadImageHelper.uploadImages(List.of(panImage)).getFileNames().get(0)
                                        : null
                        )
                        .aadharCardNo(input.getAadharInput().getAddharNo())
                        .aadharCardDoc(
                                aadharImage != null && !aadharImage.isEmpty()
                                        ? uploadImageHelper.uploadImages(List.of(aadharImage)).getFileNames().get(0)
                                        : null
                        )
                        .bankPassbook(
                                bankPassbookImage != null && !bankPassbookImage.isEmpty()
                                        ? uploadImageHelper.uploadImages(List.of(bankPassbookImage)).getFileNames().get(0)
                                        : null
                        )
                        .policeVerificationDoc(
                                policeVerificationImage != null && !policeVerificationImage.isEmpty()
                                        ? uploadImageHelper.uploadImages(List.of(policeVerificationImage)).getFileNames().get(0)
                                        : null
                        )

                        .password(passwordEncoder.encode(password))
                        .status(EfuelConstants.STATUS_ACTIVE)
                        .isSubscribed(true)
                        .firstTimeLogin(true)
                        .build();

                if (input.getDesignation().equalsIgnoreCase(EfuelConstants.Manager)) {
                    Role role = roleRepository.findById(1)
                            .orElseThrow(() -> new RuntimeException("Role not found for Manager"));
                    user.setRole(role);
                } else if (input.getDesignation().equalsIgnoreCase(EfuelConstants.Customer_Attendant)) {
                    Role role = roleRepository.findById(2)
                            .orElseThrow(() -> new RuntimeException("Role not found for Customer Attendant"));
                    user.setRole(role);
                } else {
                    throw new RuntimeException("Invalid designation. Must be 'Manager' or 'Customer Attendant'.");
                }

                User savedUser = userRepository.save(user);

                PetrolPumpEmployee petrolPumpEmployee = builder()
                        .employeeId(savedUser.getId())
                        .petrolPumpId(input.getPetrolPumpId())
                        .build();
                petrolPumpEmployeeRepository.save(petrolPumpEmployee);

//                String messageBody = "Hi, This password: " + password + " is for Employee: " + savedUser.getFullName();
//                String messageSubject = savedUser.getFullName() + "'s password details";

//          mailHelper.sendEmailForPass(creatorEmail, messageBody, messageSubject);

                return Map.of(
                        EfuelConstants.MESSAGE, "Employee added successfully",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            }

            return Map.of(
                    EfuelConstants.MESSAGE, "Please provide valid details for adding an employee.",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
            );
        } catch (Exception e) {
            log.error("Error on adding employee to a petrol pump: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public Map<String, Object> removeEmployee(Integer employeeId) {
        try {
            if (employeeId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            User user = userRepository.findById(employeeId).orElseThrow(() -> new RuntimeException("Employee not found"));
            user.setStatus(EfuelConstants.STATUS_INACTIVE);
            userRepository.save(user);
            return Map.of(EfuelConstants.MESSAGE, "User has been removed successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on removing employee: {}", e.getMessage());
            throw e;
        }
    }

//    @Override
//    public Map<String, Object> editEmployee(String employeeData, MultipartFile profileImage, MultipartFile panImage, MultipartFile aadharImage, MultipartFile bankPassbookImage, MultipartFile policeVerificationImage) throws Exception {
//        try {
//            EmployeeInput input = EfuelUtil.convertToJson(employeeData, EmployeeInput.class);
//            if (input != null) {
//                if (input.getEmployeeId() == null) {
//                    throw new RuntimeException("Please provide employee id for update");
//                }
//                User employee = userRepository.findById(input.getEmployeeId()).orElseThrow(() -> new RuntimeException("Employee not found"));
//                if (input.getPhone() != null && !input.getPhone().equals(employee.getMobile())) {
//                    if (userRepository.existsByMobile(input.getPhone())) {
//                        throw new RuntimeException("Mobile number already exists. Please use a different number.");
//                    }
//                    employee.setMobile(input.getPhone());
//                }
//                Optional.ofNullable(input.getSecondaryPhone()).ifPresent(employee::setSecondaryContact);
//                Optional.ofNullable(input.getDesignation()).ifPresent(designation -> {
//                    if (designation.equalsIgnoreCase(EfuelConstants.Manager)) {
//                        Role role = roleRepository.findById(1).orElse(null);
//                        employee.setDesignation(input.getDesignation());
//                        employee.setRole(role);
//                    }
//                    if (designation.equalsIgnoreCase(EfuelConstants.Customer_Attendant)) {
//                        Role role = roleRepository.findById(2).orElse(null);
//                        employee.setDesignation(input.getDesignation());
//                        employee.setRole(role);
//                    }
//                });
//                Optional.ofNullable(input.getBloodGroup()).ifPresent(employee::setBloodGroup);
//                Optional.ofNullable(input.getFullName()).ifPresent(employee::setFullName);
//                Optional.ofNullable(input.getDateOfJoin()).ifPresent(employee::setDateOfJoining);
//                if (profileImage != null && !profileImage.isEmpty()) {
//                    EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getProfilePicture());
//                    String profileFileName = uploadImageHelper.uploadImages(List.of(profileImage)).getFileNames().get(0);
//                    employee.setProfilePicture(profileFileName);
//                }
//                if (panImage != null && !panImage.isEmpty()) {
//                    EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getPanCardDoc());
//                    String panFileName = uploadImageHelper.uploadImages(List.of(panImage)).getFileNames().get(0);
//                    employee.setPanCardDoc(panFileName);
//                }
//                if (aadharImage != null && !aadharImage.isEmpty()) {
//                    EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getAadharCardDoc());
//                    String aadharFileName = uploadImageHelper.uploadImages(List.of(aadharImage)).getFileNames().get(0);
//                    employee.setAadharCardDoc(aadharFileName);
//                }
//                if (bankPassbookImage != null && !bankPassbookImage.isEmpty()) {
//                    EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getBankPassbook());
//                    String bankPassbookFileName = uploadImageHelper.uploadImages(List.of(bankPassbookImage)).getFileNames().get(0);
//                    employee.setBankPassbook(bankPassbookFileName);
//                }
//                if (policeVerificationImage != null && !policeVerificationImage.isEmpty()) {
//                    EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getPoliceVerificationDoc());
//                    String policeVerificationFileName = uploadImageHelper.uploadImages(List.of(policeVerificationImage)).getFileNames().get(0);
//                    employee.setPoliceVerificationDoc(policeVerificationFileName);
//                }
//                User saveUser = userRepository.save(employee);
//
//                return Map.of(EfuelConstants.MESSAGE, "Profile updated successfully", "updatedImageName", saveUser.getProfilePicture() != null ? saveUser.getProfilePicture() : null,  EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            }
//            return Map.of(EfuelConstants.MESSAGE, "Please provide valid Employee details for updated", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//        } catch (Exception e) {
//            e.printStackTrace();
//            log.error("Error on updating employee details: {}", e.getMessage());
//            throw e;
//        }
//    }

    @Override
    public Map<String, Object> editEmployee(
            String employeeData,
            MultipartFile profileImage,
            MultipartFile panImage,
            MultipartFile aadharImage,
            MultipartFile bankPassbookImage,
            MultipartFile policeVerificationImage) {

        Map<String, Object> response = new HashMap<>();

        try {
            EmployeeInput input = EfuelUtil.convertToJson(employeeData, EmployeeInput.class);

            if (input == null || input.getEmployeeId() == null) {
                response.put(EfuelConstants.MESSAGE, "Please provide employee id for update");
                response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
                return response;
            }

            User employee = userRepository.findById(input.getEmployeeId())
                    .orElseThrow(() -> new RuntimeException("Employee not found"));

            /* ================= MOBILE CHECK ================= */
            if (input.getPhone() != null && !input.getPhone().equals(employee.getMobile())) {
                if (userRepository.existsByMobile(input.getPhone())) {
                    throw new RuntimeException("Mobile number already exists. Please use a different number.");
                }
                employee.setMobile(input.getPhone());
            }

            Optional.ofNullable(input.getSecondaryPhone())
                    .ifPresent(employee::setSecondaryContact);

            Optional.ofNullable(input.getBloodGroup())
                    .ifPresent(employee::setBloodGroup);

            Optional.ofNullable(input.getFullName())
                    .ifPresent(employee::setFullName);

            Optional.ofNullable(input.getDateOfJoin())
                    .ifPresent(employee::setDateOfJoining);

            /* ================= DESIGNATION & ROLE ================= */
            Optional.ofNullable(input.getDesignation())
                    .map(String::trim)
                    .filter(d -> !d.isEmpty())
                    .ifPresent(designation -> {
                        employee.setDesignation(designation);

                        if (EfuelConstants.Manager.equalsIgnoreCase(designation)) {
                            roleRepository.findById(1).ifPresent(employee::setRole);
                        } else if (EfuelConstants.Customer_Attendant.equalsIgnoreCase(designation)) {
                            roleRepository.findById(2).ifPresent(employee::setRole);
                        }
                    });

            /* ================= IMAGE UPDATES ================= */
            updateImage(profileImage, employee.getProfilePicture(), employee::setProfilePicture);
            updateImage(panImage, employee.getPanCardDoc(), employee::setPanCardDoc);
            updateImage(aadharImage, employee.getAadharCardDoc(), employee::setAadharCardDoc);
            updateImage(bankPassbookImage, employee.getBankPassbook(), employee::setBankPassbook);
            updateImage(policeVerificationImage, employee.getPoliceVerificationDoc(), employee::setPoliceVerificationDoc);

            User savedUser = userRepository.save(employee);

            response.put(EfuelConstants.MESSAGE, "Profile updated successfully");
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

            if (savedUser.getProfilePicture() != null) {
                response.put("updatedImageName", savedUser.getProfilePicture());
            }

            return response;

        } catch (Exception e) {
            log.error("Error on updating employee details", e);
            response.put(EfuelConstants.MESSAGE, e.getMessage() != null ? e.getMessage() : "Something went wrong");
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
            return response;
        }
    }

    private void updateImage(MultipartFile file, String oldImage, Consumer<String> setter) throws Exception {
        if (file != null && !file.isEmpty()) {
            if (oldImage != null) {
                EfuelUtil.deleteImageFromFileSystem(imagePath + oldImage);
            }
            String newFileName = uploadImageHelper
                    .uploadImages(List.of(file))
                    .getFileNames()
                    .get(0);
            setter.accept(newFileName);
        }
    }



    @Override
    public Map<String, Object> getAllEmployeePanAddharPolicVerification(Integer userId) throws Exception {
        try {
            if (userId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            User user = userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
            EmployeeResponse employeeResponse = EmployeeResponse.builder()
                    .panResponse(new PanResponse(user.getPanCardNo(), user.getPanCardDoc(), null))
                    .aadharResponse(new AadharResponse(user.getAadharCardNo(), user.getAadharCardDoc(), null))
                    .policeVerificationResponse(new PoliceVerificationResponse(user.getPoliceVerificationDoc(), null))
                    .bankPassbookResponse(new BankPassbookResponse(user.getBankPassbook(), null))
                    .build();
            return Map.of(EfuelConstants.MESSAGE, "employee document response", "employee_doc_list", employeeResponse, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting Employee documents: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAttendanceDetails(Integer userId) {
        try {
            if (userId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("hh:mm a");
            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

            List<AttendanceDetails> attendanceDetails = attendanceDetailsRepository.findByUserId(userId);
            if (CollectionUtils.isNotEmpty(attendanceDetails)) {
                List<AttendanceDetailsResponse> responses = attendanceDetails.stream()
                        .map(attendance -> AttendanceDetailsResponse.builder()
                                .id(attendance.getId())
                                .status(attendance.getStatus().equalsIgnoreCase("Ongoing") ? "InShift" : attendance.getStatus())
                                .startDate(attendance.getStartDate() != null ? attendance.getStartDate().format(formatter) : null)
                                .endDate(attendance.getEndDate() != null ? attendance.getEndDate().format(formatter) : null)
                                .date(attendance.getDate() != null ? attendance.getDate() : attendance.getStartDate().format(dateFormatter))
                                .build())
                        .toList();
                return Map.of(EfuelConstants.MESSAGE, "Attendance details", "attendance_list", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "Attendance details not found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting attendance details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public byte[] getAttendanceExcel(Integer userId, String fromDate, String toDate) throws IOException {
        if (userId == null || fromDate == null || toDate == null) {
            throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
        }

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("hh:mm a");
        List<AttendanceDetailsExcelResponse> attendanceDetails = attendanceDetailsRepository
                .findByUserIdAndStartDateAndToDate(userId, fromDate, toDate);

        if (attendanceDetails == null || attendanceDetails.isEmpty()) {
            throw new RuntimeException("No attendance data found for the given criteria.");
        }
        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Attendance Report");

            // Header
            Row header = sheet.createRow(0);
            String[] columns = {"ID", "Status", "Start Time", "End Time", "Date", "Full Name", "Designation"};
            for (int i = 0; i < columns.length; i++) {
                header.createCell(i).setCellValue(columns[i]);
            }

            // Data Rows
            int rowIdx = 1;
            for (AttendanceDetailsExcelResponse response : attendanceDetails) {
                Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(response.getId());
                row.createCell(1).setCellValue(response.getStatus());
                row.createCell(2).setCellValue(response.getStartDate() != null ? response.getStartDate().format(formatter) : "00:00 am");
                row.createCell(3).setCellValue(response.getEndDate() != null ? response.getEndDate().format(formatter) : "00:00 pm");
                row.createCell(4).setCellValue(response.getDate());
                row.createCell(5).setCellValue(response.getFullName());
                row.createCell(6).setCellValue(response.getDesignation());
            }

            // Autosize columns
            for (int i = 0; i < columns.length; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(out);
            return out.toByteArray();
        } catch (Exception e) {
            log.error("Error generating attendance Excel report: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Override
    public byte[] getEmployeeExcel(Integer petrolPumpId, String fromDate, String toDate) throws IOException {
        try {
            if (petrolPumpId == null || fromDate == null || toDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            // Convert input strings into proper format
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            String fromDateStr = LocalDate.parse(fromDate, formatter).format(formatter);
            String toDateStr = LocalDate.parse(toDate, formatter).format(formatter);

            // Fetch data from repository
            List<AttendanceDetailsExcelProjection> responses =
                    attendanceDetailsRepository.findByPetrolPumpIdAndStartDateAndToDate(
                            petrolPumpId, fromDateStr, toDateStr);

            if (CollectionUtils.isEmpty(responses)) {
                throw new RuntimeException(EfuelConstants.NO_ATTENDANCE_DATA_FOUND_FOR_THE_GIVEN_DATE_REANGE);
            }

            Workbook workbook = new XSSFWorkbook();
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Sheet sheet = workbook.createSheet("Employee Attendance");

            // ✅ Header row
            Row headerRow = sheet.createRow(0);
            String[] headers = {
                    "Date", "Status", "Employee Name", "Designation"
            };
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
            }

            int rowNum = 1;

            // ✅ Write projection fields
            for (AttendanceDetailsExcelProjection item : responses) {
                Row row = sheet.createRow(rowNum++);
                String formattedDate = item.getAttendanceDate() != null
                        ? item.getAttendanceDate().format(formatter)
                        : "";

                row.createCell(0).setCellValue(formattedDate);           // Date
                row.createCell(1).setCellValue(item.getAttendanceStatus());        // Status
                row.createCell(2).setCellValue(item.getFullName());                // Employee Name
                row.createCell(3).setCellValue(item.getDesignation());             // Designation
            }

            // ✅ Autosize columns
            for (int i = 0; i < headers.length; i++) {
                sheet.autoSizeColumn(i);
            }

            workbook.write(out);
            return out.toByteArray();

        } catch (Exception e) {
            log.error("Error on generating employee excel report: {}", e.getMessage(), e);
            throw e;
        }
    }



    @Override
    public Map<String, Object> getAllAcceptedTransactionType(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<TransactionTypeResponse> responses = transactionTypeRepository.getAllTransactionTypeByPetrolPumpId(petrolPumpId);
            if (CollectionUtils.isNotEmpty(responses)) {
                return Map.of(EfuelConstants.MESSAGE, "All accepted transaction type", "transaction_type_list", responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No transaction type found for this petrol pump", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting accepted transaction type: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> activeOrInactiveTransactionType(Integer id, Boolean isActive) {
        try {
            if (id == null || isActive == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            TransactionType transactionType = transactionTypeRepository.findById(id).orElseThrow(() -> new RuntimeException(EfuelConstants.TRANSACTION_TYPE_NOT_FOUND_FOR_THIS_ID + id));
            if (transactionType.getIsActive() == isActive) {
                throw new RuntimeException("Your given status and existing status is same please provide different status");
            }
            transactionType.setIsActive(isActive);
            transactionTypeRepository.save(transactionType);
            return Map.of(EfuelConstants.MESSAGE, "Payment status updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on activate or deactivate transaction type: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getDgFuelAndExpenseStatus(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<AdminApprovals> adminApprovals = adminApprovalsRepository.findByPetrolPumpIdOrderByIdAsc(petrolPumpId);
            if (CollectionUtils.isNotEmpty(adminApprovals)) {
                return Map.of(EfuelConstants.MESSAGE, "Dg fuel and Expense status", "dgFuel_expense_list", adminApprovals, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "Dg fuel and Expense status not found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting Dg fuel and expense status details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> activeOrInactiveDgFuelAndExpenseStatus(Integer id, Boolean isActive) {
        try {
            if (id == null || isActive == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            AdminApprovals adminApprovals = adminApprovalsRepository.findById(id).orElseThrow(() -> new RuntimeException(EfuelConstants.ADMIN_APPROVAL_NOT_FOUND_FOR_THIS_ID + id));
            if (adminApprovals.getIsActive() == isActive) {
                throw new RuntimeException("Your given status and existing status is same please provide different status");
            }
            adminApprovals.setIsActive(isActive);
            adminApprovalsRepository.save(adminApprovals);
            return Map.of(EfuelConstants.MESSAGE, "Dgfuel or expense status updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on updating Dgfuel and Expense status: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> notificationSettingsForDensityRegister(Integer petrolPumpId, String notificationType) {
        try {
            if (petrolPumpId == null || notificationType == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            PetrolPump petrolPump = petrolPumpRepository.findById(petrolPumpId)
                    .orElseThrow(() -> new RuntimeException(EfuelConstants.PETROL_PUMP_NOT_FOUND_FOR_THIS_ID + petrolPumpId));

            if (notificationType.equalsIgnoreCase(Optional.ofNullable(petrolPump.getNotificationType()).orElse(""))) {
                throw new RuntimeException("Your given notification type and existing notification type is same please provide different notification type");
            }

            petrolPump.setNotificationType(notificationType);
            petrolPumpRepository.save(petrolPump);

            NotificationDetails details = new NotificationDetails();
            details.setTitle("Notification Updated");
            details.setSubject("Updated to: " + notificationType);
            details.setNotificationType(notificationType);
            details.setStatus("ACTIVE");
            details.setPetrolPumpId(petrolPumpId);
            NotificationDetails saveNotificationDetails = notificationDetailsRepository.save(details);

            if (saveNotificationDetails.getNotificationType().equalsIgnoreCase(EfuelConstants.EVERY_DAY)){
                DensityRegisterNotificationSetting setting = densityRegisterNotificationSettingRepository.findByPetrolPumpId(petrolPumpId)
                        .orElse(null);
                if (setting == null) {
                    setting = new DensityRegisterNotificationSetting();
                    setting.setPetrolPumpId(petrolPumpId);
                    setting.setNotificationIntervalInDays(1);
                } else {
                    setting.setNotificationIntervalInDays(1);
                }
                densityRegisterNotificationSettingRepository.save(setting);
            }

            if (saveNotificationDetails.getNotificationType().equalsIgnoreCase(EfuelConstants.ONCE_IN_THREE_DAY)){
                DensityRegisterNotificationSetting setting = densityRegisterNotificationSettingRepository.findByPetrolPumpId(petrolPumpId)
                        .orElse(null);
                if (setting == null) {
                    setting = new DensityRegisterNotificationSetting();
                    setting.setPetrolPumpId(petrolPumpId);
                    setting.setNotificationIntervalInDays(3);
                } else {
                    setting.setNotificationIntervalInDays(3);
                }
                densityRegisterNotificationSettingRepository.save(setting);
            }
            if (saveNotificationDetails.getNotificationType().equalsIgnoreCase(EfuelConstants.ONCE_IN_SEVEN_DAY)){
                DensityRegisterNotificationSetting setting = densityRegisterNotificationSettingRepository.findByPetrolPumpId(petrolPumpId)
                        .orElse(null);
                if (setting == null) {
                    setting = new DensityRegisterNotificationSetting();
                    setting.setPetrolPumpId(petrolPumpId);
                    setting.setNotificationIntervalInDays(7);
                } else {
                    setting.setNotificationIntervalInDays(7);
                }
                densityRegisterNotificationSettingRepository.save(setting);
            }

            List<NotificationDetails> recentNotifications =
                    notificationDetailsRepository.findByPetrolPumpIdOrderByCreatedTimeDesc(petrolPumpId);

            return Map.of(
                    EfuelConstants.MESSAGE, "Notification set successfully",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS,
                    "recentNotifications", recentNotifications
            );

        } catch (Exception e) {
            log.error("Error on setting notification for density register: {}", e.getMessage());
            throw e;
        }
    }
    @Override
    public Map<String, Object> getCustomerProfileDetails(Integer petrolPumpId, Integer customerId) throws Exception {
        try {
            if (petrolPumpId == null || customerId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Optional<Customer> optionalCustomer = customerRepository.findByCustomerIdAndPetrolPumpIdWithVehicles(customerId, petrolPumpId);
            if (optionalCustomer.isEmpty()) {
                throw new RuntimeException(EfuelConstants.CUSTOMER_NOT_FOUND);
            }

            Customer customer = optionalCustomer.get();


            List<CustomerVehicleResponse> vehicles = customer.getVehicleDetailsTables().stream()
                    .filter(vehicle -> EfuelConstants.STATUS_ACTIVE.equalsIgnoreCase(vehicle.getStatus()))
                    .map(vehicle -> new CustomerVehicleResponse(
                            vehicle.getId(),
                            vehicle.getVehicleType(),
                            vehicle.getVehicleNumber(),
                            vehicle.getFuelType(),
                            vehicle.getTankCapacity()
                    ))
                    .toList();

            CreditTermsResponse creditTerms = new CreditTermsResponse(
                    customer.getStartDate() != null ? customer.getStartDate().toString() : null,
                    customer.getEndDate() != null ? customer.getEndDate().toString() : null,
                    customer.getRepaymentTerm(),
                    customer.getInterestRate()
            );

            CustomerProfileResponse profileResponse = new CustomerProfileResponse(
                    customer.getId(),
                    customer.getName(),
                    customer.getLimitAmount() - customer.getDueAmount(),
                    customer.getLimitAmount(),
                    customer.getEndDate() != null ? customer.getEndDate().format(DateTimeFormatter.ofPattern("MM/yy")) : null,
                    customer.getPhoneNumber(),
                    customer.getAddress(),
                    customer.getDueAmount(),
                    customer.getCompanyName(),
                    customer.getIdentityProofFilename(),
                    null,
                    customer.getBlankChequeFilename(),
                    null,
                    vehicles,
                    creditTerms
            );

            return Map.of(EfuelConstants.MESSAGE, "Customer profile response", "profile_data", profileResponse, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting customer profile details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> deleteCreditCustomer(Integer customerId) {
        try {
            if (customerId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Customer customer = customerRepository.findById(customerId).orElseThrow(() -> new RuntimeException(EfuelConstants.CUSTOMER_NOT_FOUND));
            customer.setStatus(EfuelConstants.STATUS_INACTIVE);
            customerRepository.save(customer);
            List<VehicleDetailsTable> vehicles = vehicleDetailsTableRepository.findByCustomerId(customerId);
            if (CollectionUtils.isNotEmpty(vehicles)) {
                vehicles.forEach(vehicle -> {
                    vehicle.setStatus(EfuelConstants.STATUS_INACTIVE);
                });
                vehicleDetailsTableRepository.saveAll(vehicles);
            }
            return Map.of(EfuelConstants.MESSAGE, "Credit customer deleted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on deleting credit customer: {}", e.getMessage());
            throw e;
        }
    }

    public List<NotificationResponse> sendAllNotifications(Integer userId, Integer petrolPumpId) {
        Optional<User> optionalUser = userRepository.findById(userId);
        if (optionalUser.isEmpty() || optionalUser.get().getDeviceId() == null) {
            return List.of(new NotificationResponse(0, "Error", "User not found or device ID is missing.", "", false, ""));
        }

        List<UserNoticeMapping> allNotices = userNoticeMappingRepository.findByReceiverId(userId);
        if (allNotices.isEmpty()) {
            return List.of(new NotificationResponse(0, "Info", "No notifications found for this user.", "", false, ""));
        }

        // Collect all notification IDs
        List<Integer> notificationIds = allNotices.stream()
                .map(UserNoticeMapping::getNotificationId)
                .toList();

        // Fetch all NotificationDetails for the user + petrolPumpId in one query
        List<NotificationDetails> notificationDetailsList =
                notificationDetailsRepository.findByIdsAndPetrolPumpId(notificationIds, petrolPumpId);

        if (notificationDetailsList.isEmpty()) {
            return List.of(new NotificationResponse(0, "Info", "No matching notifications for petrol pump.", "", false, ""));
        }

        // Map details by ID for fast lookup
        Map<Integer, NotificationDetails> detailsMap = notificationDetailsList.stream()
                .collect(Collectors.toMap(NotificationDetails::getId, nd -> nd));

        List<NotificationResponse> responses = allNotices.stream()
                .filter(mapping -> detailsMap.containsKey(mapping.getNotificationId()))
                .map(mapping -> {
                    NotificationDetails details = detailsMap.get(mapping.getNotificationId());
                    return new NotificationResponse(
                            mapping.getNotificationId(),
                            details.getTitle(),
                            details.getSubject(),
                            details.getStatus(),
                            mapping.getIsRead(),
                            details.getCreatedTime()
                    );
                })
                .sorted((n1, n2) -> n2.getCreatedTime().compareTo(n1.getCreatedTime()))
                .toList();

        return responses;
    }



    @Transactional
    public String markSelectedNotificationsAsRead(Integer userId, Integer petrolPumpId, List<Integer> notificationIds) {
        int updatedCount = userNoticeMappingRepository.markSelectedNotificationsAsRead(userId, petrolPumpId, notificationIds);

        return updatedCount == 0
                ? "No notifications updated for this petrol pump."
                : updatedCount + " notifications marked as read.";
    }

    @Override
    public Map<String, Object> updatePassword(PasswordInput passwordInput) {
        try {
            if (passwordInput == null ||
                    passwordInput.getNewPassword() == null ||
                    passwordInput.getConfirmPassword() == null ||
                    passwordInput.getUserId() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            User user = userRepository.findById(passwordInput.getUserId())
                    .orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));

            // Check if new password and confirm password match
            if (!passwordInput.getNewPassword().equals(passwordInput.getConfirmPassword())) {
                return Map.of(
                        EfuelConstants.MESSAGE, "New password and Confirm password do not match",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
                );
            }

            // Check if new password is same as existing password
            if (passwordEncoder.matches(passwordInput.getNewPassword(), user.getPassword())) {
                return Map.of(
                        EfuelConstants.MESSAGE, "New password cannot be same as the current password",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
                );
            }

            // Save new password
            user.setPassword(passwordEncoder.encode(passwordInput.getNewPassword()));
            user.setFirstTimeLogin(false);
            userRepository.save(user);

            return Map.of(
                    EfuelConstants.MESSAGE, "New password created successfully! Please use it for future logins",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );

        } catch (Exception e) {
            log.error("Error on updating password: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> sendOtp(String emailId) {
        try {
            if (emailId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            User user = userRepository.findByEmailId(emailId)
                    .orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));

            String otp = EfuelUtil.generateNumericOTP();
            String subject = "OTP for Password Reset";

            Boolean isMailSend = mailHelper.sendEmailForOtp(emailId, user.getFullName(), otp, subject);

            if (isMailSend) {
                LocalDateTime otpExpireTime = LocalDateTime.now().plusMinutes(5);
                Map<String, Object> otpData = new HashMap<>();
                otpData.put("otp", otp);
                otpData.put("expiresAt", otpExpireTime);
                storedOpt.put(emailId, otpData);
                return Map.of(
                        EfuelConstants.MESSAGE, "We have sent a 4-digit OTP to your email " + emailId,
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            }

            return Map.of(
                    EfuelConstants.MESSAGE, "Failed to send OTP email.",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );
        } catch (Exception e) {
            log.error("Error sending OTP email: {}", e.getMessage());
            throw e;
        }
    }



    @Override
    public Map<String, Object> validateOtp(String emailId, String otp) {
        try {
            if (emailId == null || otp == null || emailId.isEmpty() || otp.isEmpty()) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            if (!storedOpt.containsKey(emailId)) {
                throw new RuntimeException(EfuelConstants.NO_OTP_FOUND_FOR_THIS_EMAIL_OR_OTP_ALREADY_USED_EXPIRED);
            }

            Map<String, Object> otpData = (Map<String, Object>) storedOpt.get(emailId);
            String storedOtpValue = otpData.get("otp").toString();
            LocalDateTime expireTime = (LocalDateTime) otpData.get("expiresAt");
            if (LocalDateTime.now().isAfter(expireTime)) {
                storedOpt.remove(emailId); // Optional: clean up expired OTP
                throw new RuntimeException(EfuelConstants.OTP_HAS_EXPIRED);
            }
            if (!storedOtpValue.equals(otp)) {
                throw new RuntimeException(EfuelConstants.INVALID_OTP);
            }
            storedOpt.remove(emailId);
            return Map.of(EfuelConstants.MESSAGE, "Otp validate successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on validating otp: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> resetPassword(ResetPasswordInput input) {
        Map<String, Object> response = new HashMap<>();
        try {
            if (input == null ||
                    input.getNewPassword() == null ||
                    input.getConfirmNewPassword() == null) {
                throw new RuntimeException("Please provide all the required details");
            }

            if (!input.getNewPassword().equals(input.getConfirmNewPassword())) {
                throw new RuntimeException("Passwords do not match");
            }

            User user;

            // Case 1: Admin (use emailId)
            if (input.getEmailId() != null && !input.getEmailId().isBlank()) {
                user = userRepository.findByEmailId(input.getEmailId())
                        .orElseThrow(() -> new RuntimeException("Invalid Email ID"));
            }
            // Case 2: Manager or Customer Attendant (use userId)
            else if (input.getUserId() != null) {
                user = userRepository.findById(input.getUserId())
                        .orElseThrow(() -> new RuntimeException("User not found with given ID"));
            } else {
                throw new RuntimeException("Please provide either emailId or userId");
            }

            if (passwordEncoder.matches(input.getNewPassword(), user.getPassword())) {
                throw new RuntimeException("New password cannot be the same as the old password");
            }

            // Set the new encoded password
            user.setPassword(passwordEncoder.encode(input.getNewPassword()));
            
            // Set firstTimeLogin = true for Manager or Attendant
            int roleId = user.getRole().getId();
            if (roleId == 1 || roleId == 2) {
                user.setFirstTimeLogin(true);
            }

            userRepository.save(user);

            response.put("message", "Password reset successful");
            return response;
        } catch (RuntimeException e) {
            log.error("Error in resetPassword: {}", e.getMessage());
            throw e;
        }
    }





    @Override
    public Map<String, Object> editCustomerAttendanceProfilePic(String profileData, MultipartFile file) throws Exception {
        try {
            if (profileData == null || file == null || file.isEmpty()) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            UserInput input = EfuelUtil.convertToJson(profileData, UserInput.class);
            if (input != null) {
                User user = userRepository.findById(input.getUserId()).orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));
                user.setProfilePicture(uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0));
                userRepository.save(user);
                return Map.of(EfuelConstants.MESSAGE, "Profile image updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "Profile image not updated ", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on updating profile picture: {}", e.getMessage());
            throw e;
        }
    }

    private static boolean isInValidCertificateInput(List<MultipartFile> files, CertificateInput certificateInput) {
        return certificateInput == null || certificateInput.getCertificateName() == null || certificateInput.getExpireDate() == null || certificateInput.getPetrolPumpId() == null || files.isEmpty()
                || files.stream().allMatch(MultipartFile::isEmpty);
    }

    @Override
    public Map<String, Object> reNewSubscription(SubscriptionDetailsInput subscriptionDetailsInput) throws Exception {
        try {
            if (subscriptionDetailsInput == null || subscriptionDetailsInput.getPetrolPumpId() == null || subscriptionDetailsInput.getSubscriptionEndDate() == null || subscriptionDetailsInput.getSubscriptionStartDate() == null || subscriptionDetailsInput.getSubscriptionType() == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            String petrolPumpName = petrolPumpRepository.findPetrolPumpNameById(subscriptionDetailsInput.getPetrolPumpId());
            SuperAdminSubscriptionApproval existingApproval = superAdminSubscriptionApprovalRepository.findByPetrolPumpIdAndStatusPending(subscriptionDetailsInput.getPetrolPumpId());
            if (existingApproval != null) {
                return Map.of(EfuelConstants.MESSAGE, "There is already a pending subscription renewal request for this petrol pump. Please contact the super admin for approval.", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            SuperAdminSubscriptionApproval newApproval = SuperAdminSubscriptionApproval.builder()
                    .petrolPumpId(subscriptionDetailsInput.getPetrolPumpId())
                    .subscriptionStartDate(subscriptionDetailsInput.getSubscriptionStartDate())
                    .subscriptionEndDate(subscriptionDetailsInput.getSubscriptionEndDate())
                    .subscriptionType(subscriptionDetailsInput.getSubscriptionType())
                    .status(EfuelConstants.PENDING)
                    .petrolPumpName(petrolPumpName)
                    .build();
            superAdminSubscriptionApprovalRepository.save(newApproval);
            return Map.of(EfuelConstants.MESSAGE, "Subscription renewal request has been sent to the super admin for approval.",
                           EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on renewing subscription: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAllPendingSubscriptionApproval() {
        try {
            List<SuperAdminSubscriptionApproval> pendingApprovals = superAdminSubscriptionApprovalRepository.findAllByStatus(EfuelConstants.PENDING.toLowerCase());
            if (CollectionUtils.isNotEmpty(pendingApprovals)) {
                return Map.of(EfuelConstants.MESSAGE, "All pending subscription approvals", "pending_subscription_approvals", pendingApprovals, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "No pending subscription approvals found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on getting all pending subscription approvals: {}", e.getMessage());
            throw e;
        }
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> approveSubscription(SubscriptionDetailsInput subscriptionDetailsInput) throws Exception {
        try {
            if (subscriptionDetailsInput == null || subscriptionDetailsInput.getSubscriptionReqId() == null || subscriptionDetailsInput.getSuperAdminId() == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            SuperAdminSubscriptionApproval approval = superAdminSubscriptionApprovalRepository.findById(subscriptionDetailsInput.getSubscriptionReqId())
                    .orElseThrow(() -> new RuntimeException(EfuelConstants.SUBSCRIPTION_REQUEST_NOT_FOUND));
            User superAdmin = userRepository.findById(subscriptionDetailsInput.getSuperAdminId())
                    .orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));

            approval.setStatus(EfuelConstants.APPROVED);
            approval.setApprovedBy(superAdmin.getFullName());
            SuperAdminSubscriptionApproval saveApproval = superAdminSubscriptionApprovalRepository.save(approval);
            SubscriptionDetails subscriptionDetails = subscriptionDetailsRepository.findByPetrolPumpId(approval.getPetrolPumpId()).orElseThrow(()-> new RuntimeException(EfuelConstants.SUBSCRIPTION_DETAILS_NOT_FOUND));
            subscriptionDetails.setSubscriptionType(saveApproval.getSubscriptionType());
            subscriptionDetails.setSubscriptionStartDate(saveApproval.getSubscriptionStartDate());
            subscriptionDetails.setSubscriptionEndDate(saveApproval.getSubscriptionEndDate());
            subscriptionDetails.setStatus(EfuelConstants.STATUS_ACTIVE);
            subscriptionDetailsRepository.save(subscriptionDetails);
            return Map.of(EfuelConstants.MESSAGE, "Subscription approved successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on approving subscription: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public CreditRequestResponse getCreditRequest(Integer petrolPumpId, Integer userId) {
        boolean approved = creditRepository.existsApprovedRequest(petrolPumpId, userId);
        return new CreditRequestResponse(approved);
    }

    @Override
    public List<UserResponseDTO> getUsersByPumpAndRole(Integer petrolPumpId, Integer roleId) {
        List<Object[]> results = userRepository.findUsersByPumpAndRole(petrolPumpId, roleId);

        if (results == null || results.isEmpty()) {
            return List.of(); // return empty list
        }

        return results.stream()
                .map(obj -> UserResponseDTO.builder()
                        .petrolPumpId((Integer) obj[0])
                        .userId((Integer) obj[1])
                        .userName((String) obj[2])
                        .roleName((String) obj[3])
                        .roleId((Integer) obj[4])
                        .image((String) obj[5])
                        .deviceId((String) obj[6])
                        .build())
                .toList();
    }

    @Override
    public void sendExpiringCertificateNotifications() {
        List<Certificate> certificates = certificateRepository.findAll();
        DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        LocalDate today = LocalDate.now();

        // Step 1: Filter certificates expiring in next 30 days
        List<Certificate> expiringCertificates = certificates.stream()
                .filter(cert -> {
                    try {
                        String expireDateStr = cert.getExpireDate();
                        if (expireDateStr == null || expireDateStr.isBlank()) return false;

                        LocalDate expireDate = LocalDate.parse(expireDateStr, FORMATTER);
                        System.err.println("Checking certificate: " + cert.getCertificateName() + ", Expiry: " + expireDate);

                        // ✅ Include both expired and soon-to-expire (within 30 days)
                        long daysDiff = ChronoUnit.DAYS.between(today, expireDate);
                        return daysDiff <= 30; // includes negatives (already expired) and up to +30
                    } catch (Exception e) {
                        return false;
                    }
                })
                .toList();

        if (expiringCertificates.isEmpty()) {
            System.err.println("No expiring certificates found");
            return;
        }

        // Step 2: Group by petrolPumpId
        Map<Integer, List<Certificate>> certificateByPump = expiringCertificates.stream()
                .collect(Collectors.groupingBy(Certificate::getPetrolPumpId));

        // Step 3: Fetch users (admin/manager) for these pumps
        Set<Integer> petrolPumpIds = certificateByPump.keySet();
        List<User> adminManagers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);

        if (adminManagers.isEmpty()) {
            System.err.println("No admin/manager users found for these petrol pumps");
            return;
        }

        // Step 4: Map users to petrol pump IDs
        List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
                adminManagers.stream().map(User::getId).collect(Collectors.toSet())
        );
        Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
                .collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));

        // Step 5: Build notifications
        List<NotificationDetails> notificationsToSave = new ArrayList<>();
        Map<Integer, String> pumpIdToBodyMap = new HashMap<>();

        for (Map.Entry<Integer, List<Certificate>> entry : certificateByPump.entrySet()) {
            Integer pumpId = entry.getKey();
            List<Certificate> certs = entry.getValue();

            // Build notification body
            StringBuilder body = new StringBuilder("Certificate Expiry Summary:\n");

            for (Certificate cert : certs) {
                try {
                    LocalDate expireDate = LocalDate.parse(cert.getExpireDate(), FORMATTER);
                    long daysLeft = ChronoUnit.DAYS.between(today, expireDate);

                    body.append("- ").append(cert.getCertificateName()).append(" (");

                    if (daysLeft == 0) {
                        body.append("expires today");
                    } else if (daysLeft > 0) {
                        body.append("expires in ").append(daysLeft)
                                .append(daysLeft == 1 ? " day" : " days");
                    } else {
                        body.append("expired ").append(Math.abs(daysLeft))
                                .append(Math.abs(daysLeft) == 1 ? " day ago" : " days ago");
                    }
                    body.append(")\n");
                } catch (Exception e) {
                    body.append("- ").append(cert.getCertificateName())
                            .append(" (invalid expiry date format: ").append(cert.getExpireDate()).append(")\n");
                }
            }

            NotificationDetails notification = new NotificationDetails();
            notification.setTitle("Certificate Expiry Alert");
            notification.setSubject(body.toString().trim());
            notification.setNotificationType("CertificateExpiry");
            notification.setStatus("Active");
            notification.setPetrolPumpId(pumpId);

            notificationsToSave.add(notification);
            pumpIdToBodyMap.put(pumpId, body.toString().trim());
        }

        // Step 6: Save all notifications
        List<NotificationDetails> savedNotifications = notificationDetailsRepository.saveAll(notificationsToSave);

        // Step 7: Map notifications by petrolPumpId
        Map<Integer, NotificationDetails> pumpIdToNotificationMap = savedNotifications.stream()
                .collect(Collectors.toMap(NotificationDetails::getPetrolPumpId, n -> n));

        // Step 8: Build all UserNoticeMappings and send push notifications
        List<UserNoticeMapping> userNoticeMappingList = new ArrayList<>();

        for (Integer pumpId : certificateByPump.keySet()) {
            NotificationDetails notification = pumpIdToNotificationMap.get(pumpId);

            // Get users assigned to this petrol pump
            List<User> usersForPump = adminManagers.stream()
                    .filter(user -> pumpId.equals(employeeToPumpMap.get(user.getId())))
                    .toList();

            if (usersForPump.isEmpty()) continue;

            // Create user-notice mappings
            for (User user : usersForPump) {
                UserNoticeMapping mapping = new UserNoticeMapping();
                mapping.setReceiverId(user.getId());
                mapping.setSenderId(null);
                mapping.setIsRead(false);
                mapping.setNotificationId(notification.getId());
                userNoticeMappingList.add(mapping);
            }

            // Send push notification to all devices for this petrol pump
            List<String> deviceTokens = usersForPump.stream()
                    .map(User::getDeviceId)
                    .filter(Objects::nonNull)
                    .distinct()
                    .toList();

            if (!deviceTokens.isEmpty()) {
                Map<String, String> data = Map.of(EfuelConstants.ACTION, EfuelConstants.CERTIFICATE_ALERT);
                NotificationRequestNew pushNotification = new NotificationRequestNew();
                pushNotification.setDeviceTokens(deviceTokens);
                pushNotification.setTitle(notification.getTitle());
                pushNotification.setBody(pumpIdToBodyMap.get(pumpId));
                pushNotification.setData(data);

                PushNotificationService.sendNotificationToMultipleDevices(pushNotification);
            }
        }
        // Step 9: Save all user-notice mappings
        userNoticeMappingRepository.saveAll(userNoticeMappingList);
    }



}



