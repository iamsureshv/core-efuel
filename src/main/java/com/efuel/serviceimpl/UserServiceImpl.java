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
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpSession;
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
import org.springframework.scheduling.annotation.Async;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

import static com.efuel.model.PetrolPumpEmployee.*;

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
    private final CreditRepository creditRepository;
    private final CertificateRepository certificateRepository;
    private final ComplianceRepository complianceRepository;
    private final SaleRepository saleRepository;
    private final DensityDetailsRepository densityDetailsRepository;
    private final AnnouncementRepository announcementRepository;
    private final CompetitorRepository competitorRepository;
    private final PasswordGenerator passwordGenerator;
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
//    private final SmsSenderHelper smsSenderHelper;
    private final DensityRegisterNotificationSettingRepository densityRegisterNotificationSettingRepository;
    private final VehicleDetailsTableRepository vehicleDetailsTableRepository;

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
    public Map<String, Object> getAllEmployee(Integer petrolPumpId, String todayDate) throws Exception {
        try {
            if (petrolPumpId == null || todayDate == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<EmployeeResponse> responses = userRepository.getAllEmployeeByPetrolPumpId(petrolPumpId, todayDate);
            System.err.println(responses.size());
            if (CollectionUtils.isNotEmpty(responses)) {
                for (EmployeeResponse employeeResponse : responses) {
                    System.err.println(employeeResponse.getProfilePicture());
                    employeeResponse.setBase64Image(retrieveImageHelper.getDecryptedImageAsBase64(employeeResponse.getProfilePicture()));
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
            System.err.println(input);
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
            nozzleRepository.saveAll(nozzles);

            return Map.of(EfuelConstants.MESSAGE, "Dispensing unit added successfully.");
        } catch (Exception e) {
            log.error("Error on adding dispensing unit: {}", e.getMessage());
            throw e;
        }
    }


//    @Override
//    public Map<String, Object> getAllDispensingUnit(Integer petrolPumpId) {
//        try {
//            if (petrolPumpId == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            List<Object[]> rows = dispensingUnitRepository.findDispensingUnitWithNozzles(petrolPumpId);
//            if (rows.isEmpty()) {
//                throw new RuntimeException("No Dispensing unit data available, please add to see.");
//            }
//
//            Map<Integer, DispensingUnitResponse> unitMap = new LinkedHashMap<>();
//
//            for (Object[] row : rows) {
//                Integer unitId = (Integer) row[0];
//                String unitSerialNo = (String) row[1];
//                String unitImage = (String) row[2];
//
//                Integer nozzleId = (Integer) row[3];
//                Integer nozzleNumber = (Integer) row[4];
//                String fuelType = (String) row[5];
//
//                DispensingUnitResponse response = unitMap.computeIfAbsent(unitId, id -> {
////                    String base64Image = null;
////                    try {
//////                        String filePath = imagePath + "/" + unitImage;
//////                        byte[] imageBytes = retrieveImageHelper.getDecryptedImage(filePath);
////                        base64Image = retrieveImageHelper.getDecryptedImageAsBase64(unitImage);
////                    } catch (Exception e) {
////                        log.error("Error decoding image for file {}: {}", unitImage, e.getMessage());
////                    }
//
//                    return new DispensingUnitResponse(id, unitSerialNo, null,unitImage, new ArrayList<>());
//                });
//
//                if (nozzleId != null) {
//                    response.getNozzleResponses().add(new NozzleResponse(nozzleId, nozzleNumber, fuelType));
//                }
//            }
//
//            return Map.of(
//                    EfuelConstants.MESSAGE, "All dispensing unit data",
//                    EfuelConstants.DISPENSING_UNIT, new ArrayList<>(unitMap.values()),
//                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
//            );
//
//        } catch (Exception e) {
//            log.error("Error on getting dispensing unit data: {}", e.getMessage());
//            throw e;
//        }
//    }

@Override
public Map<String, Object> getAllDispensingUnit(Integer petrolPumpId) {
    if (petrolPumpId == null) {
        throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
    }

    List<DispensingUnit> units = dispensingUnitRepository.findByPetrolPumpIdWithNozzles(petrolPumpId);

    if (units.isEmpty()) {
        throw new RuntimeException("No Dispensing unit data available, please add to see.");
    }

    List<DispensingUnitResponse> responses = units.stream()
            .map(du -> {
                try {
                    return new DispensingUnitResponse(
                            du.getId(),
                            du.getUnitSerialNo(),
                            null,
                            du.getDispensingUnitImage(), // or extract just file name if needed
                            du.getNozzles().stream()
                                    .map(n -> new NozzleResponse(
                                            n.getId(),
                                            n.getNozzleNumber(),
                                            n.getFuelType(),
                                            n.getTankNumber()
                                    ))
                                    .toList()
                    );
                } catch (Exception e) {
                    throw new RuntimeException(e);
                }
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

            Optional.ofNullable(dispensingUnitInput.getDispensingUnitSerialNo()).ifPresent(dispensingUnit::setUnitSerialNo);

            if (file != null && !file.isEmpty()) {
                String image = uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0);
                dispensingUnit.setDispensingUnitImage(image);
            }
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
                    nozzle = new Nozzle();
                }

                nozzle.setNozzleNumber(input.getNozzleNumber());
                nozzle.setFuelType(input.getFuelType());
                nozzle.setDispensingUnitId(dispensingUnit.getId());
                nozzle.setTankNumber(input.getTankNumber());
                finalNozzles.add(nozzle);
            }

//            dispensingUnit.setNozzle(finalNozzles);
            dispensingUnitRepository.save(dispensingUnit);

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
            List<String> certificatePdfList = uploadImageHelper.uploadImages(files).getFileNames();
            StringBuilder file = new StringBuilder();
            for (int i = 0; i < certificatePdfList.size(); i++) {
                file.append(certificatePdfList.get(i));

                if (i < certificatePdfList.size() - 1) {
                    file.append(",");
                }
            }
            Certificate oldCertificate = certificateRepository.findByCertificateNameAndPetrolPumpId(certificateInput.getCertificateName(), certificateInput.getPetrolPumpId());
            if (oldCertificate != null){
                return Map.of(EfuelConstants.MESSAGE, "Certificate with this name already exists for this petrol pump.", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
               }
            System.err.println(file);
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
            if (oldCertificate != null && oldCertificate.getCertificateName().equals(certificateInput.getCertificateName()) && oldCertificate.getExpireDate().equals(certificateInput.getExpireDate()) && files.isEmpty()){
                return Map.of(EfuelConstants.MESSAGE, "Certificate with this name already exists for this petrol pump. Please try with another name", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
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
                                String base64Image = retrieveImageHelper.getDecryptedImageAsBase64(fileName.trim());
                                ImageDetailsResponse imageDetails = new ImageDetailsResponse();
                                imageDetails.setCertificateImages(base64Image);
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
                                retrieveImageHelper.getDecryptedImageAsBase64(compliance.getToiletMaintenance())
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
                                            retrieveImageHelper.getDecryptedImageAsBase64(image)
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
                                            retrieveImageHelper.getDecryptedImageAsBase64(image)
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
            profileResponse.setBase64Image(user.getProfilePicture() != null ? retrieveImageHelper.getDecryptedImageAsBase64(user.getProfilePicture()) : null);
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
            userRepository.save(user);

            if (input.getCompanyEmail() != null) {
                PetrolPump petrolPump = petrolPumpRepository.findById(input.getPetrolPumpId()).orElseThrow(() -> new RuntimeException("PetrolPump not found"));

                petrolPump.setCompanyEmail(input.getCompanyEmail());
                petrolPumpRepository.save(petrolPump);
            }

            return Map.of(EfuelConstants.MESSAGE, "Profile has been updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on editing admin profile: {}", e.getMessage());
            throw e;
        }
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public Map<String, Object> addEmployee(String employeeData) {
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
                                input.getProfileBase64() != null
                                        ? uploadImageHelper.saveBase64Image(input.getProfileBase64())
                                        : null
                        )
                        .panCardNo(input.getPanCardInput().getPanNo())
                        .panCardDoc(
                                input.getPanCardInput() != null && input.getPanCardInput().getPanBase64() != null
                                        ? uploadImageHelper.saveBase64Image(input.getPanCardInput().getPanBase64())
                                        : null
                        )
                        .aadharCardNo(input.getAadharInput().getAddharNo())
                        .aadharCardDoc(
                                input.getAadharInput() != null && input.getAadharInput().getAddharBase64() != null
                                        ? uploadImageHelper.saveBase64Image(input.getAadharInput().getAddharBase64())
                                        : null
                        )
                        .bankPassbook(
                                input.getBankPassbookInput() != null && input.getBankPassbookInput().getBankPassbookBase64() != null
                                        ? uploadImageHelper.saveBase64Image(input.getBankPassbookInput().getBankPassbookBase64())
                                        : null
                        )
                        .policeVerificationDoc(
                                input.getPoliceVerificationInput() != null && input.getPoliceVerificationInput().getPoliceVerificationBase64() != null
                                        ? uploadImageHelper.saveBase64Image(input.getPoliceVerificationInput().getPoliceVerificationBase64())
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

                String messageBody = "Hi, This password: " + password + " is for Employee: " + savedUser.getFullName();
                String messageSubject = savedUser.getFullName() + "'s password details";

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

    @Override
    public Map<String, Object> editEmployee(String employeeData) {
        try {
            EmployeeInput input = EfuelUtil.convertToJson(employeeData, EmployeeInput.class);
            if (input != null) {
                if (input.getEmployeeId() == null) {
                    throw new RuntimeException("Please provide employee id for update");
                }
                User employee = userRepository.findById(input.getEmployeeId()).orElseThrow(() -> new RuntimeException("Employee not found"));
                Optional.ofNullable(input.getPhone()).ifPresent(employee::setMobile);
                Optional.ofNullable(input.getSecondaryPhone()).ifPresent(employee::setSecondaryContact);
                Optional.ofNullable(input.getDesignation()).ifPresent(designation -> {
                    if (designation.equalsIgnoreCase(EfuelConstants.Manager)) {
                        Role role = roleRepository.findById(1).orElse(null);
                        employee.setDesignation(input.getDesignation());
                        employee.setRole(role);
                    }
                    if (designation.equalsIgnoreCase(EfuelConstants.Customer_Attendant)) {
                        Role role = roleRepository.findById(2).orElse(null);
                        employee.setDesignation(input.getDesignation());
                        employee.setRole(role);
                    }
                });
                Optional.ofNullable(input.getBloodGroup()).ifPresent(employee::setBloodGroup);
                Optional.ofNullable(input.getFullName()).ifPresent(employee::setFullName);
                Optional.ofNullable(input.getDateOfJoin()).ifPresent(employee::setDateOfJoining);
                Optional.ofNullable(input.getProfileBase64()).ifPresent(base64 -> {
                    EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getProfilePicture());
                    String profileFileName = uploadImageHelper.saveBase64Image(base64);
                    employee.setProfilePicture(profileFileName);
                });
                Optional.ofNullable(input.getPanCardInput()).ifPresent(panCardInput -> {
                    Optional.ofNullable(panCardInput.getPanNo()).ifPresent(employee::setPanCardNo);
                    Optional.ofNullable(panCardInput.getPanBase64()).ifPresent(base64 -> {
                        EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getPanCardDoc());
                        String panDocName = uploadImageHelper.saveBase64Image(base64);
                        employee.setPanCardDoc(panDocName);
                    });
                });

                Optional.ofNullable(input.getAadharInput()).ifPresent(aadharInput -> {
                    Optional.ofNullable(aadharInput.getAddharNo()).ifPresent(employee::setAadharCardNo);
                    Optional.ofNullable(aadharInput.getAddharBase64()).ifPresent(base64 -> {
                        EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getAadharCardDoc());
                        String aadharDocName = uploadImageHelper.saveBase64Image(base64);
                        employee.setAadharCardDoc(aadharDocName);
                    });
                });

                Optional.ofNullable(input.getBankPassbookInput()).ifPresent(bankPassbookInput -> {
                    Optional.ofNullable(bankPassbookInput.getBankPassbookBase64()).ifPresent(base64 -> {
                        EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getBankPassbook());
                        String bankDocName = uploadImageHelper.saveBase64Image(base64);
                        employee.setBankPassbook(bankDocName);
                    });
                });

                Optional.ofNullable(input.getPoliceVerificationInput()).ifPresent(policeVerificationInput -> {
                    Optional.ofNullable(policeVerificationInput.getPoliceVerificationBase64()).ifPresent(base64 -> {
                        EfuelUtil.deleteImageFromFileSystem(imagePath + employee.getPoliceVerificationDoc());
                        String policeVerificationDoc = uploadImageHelper.saveBase64Image(base64);
                        employee.setPoliceVerificationDoc(policeVerificationDoc);
                    });
                });

                userRepository.save(employee);

                return Map.of(EfuelConstants.MESSAGE, "Profile updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "Please provide valid Employee details for updated", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on updating employee details: {}", e.getMessage());
            throw e;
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
                    .panResponse(new PanResponse(user.getPanCardNo(), user.getPanCardDoc(), retrieveImageHelper.getDecryptedImageAsBase64(user.getPanCardDoc())))
                    .aadharResponse(new AadharResponse(user.getAadharCardNo(), user.getAadharCardDoc(), retrieveImageHelper.getDecryptedImageAsBase64(user.getAadharCardDoc())))
                    .policeVerificationResponse(new PoliceVerificationResponse(user.getPoliceVerificationDoc(), retrieveImageHelper.getDecryptedImageAsBase64(user.getPoliceVerificationDoc())))
                    .bankPassbookResponse(new BankPassbookResponse(user.getBankPassbook(), retrieveImageHelper.getDecryptedImageAsBase64(user.getBankPassbook())))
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
            List<AttendanceDetails> attendanceDetails = attendanceDetailsRepository.findByUserId(userId);
            if (CollectionUtils.isNotEmpty(attendanceDetails)) {
                List<AttendanceDetailsResponse> responses = attendanceDetails.stream()
                        .map(attendance -> AttendanceDetailsResponse.builder()
                                .id(attendance.getId())
                                .status(attendance.getStatus().equalsIgnoreCase("Ongoing") ? "InShift" : attendance.getStatus())
                                .startDate(attendance.getStartDate() != null ? attendance.getStartDate().format(formatter) : null)
                                .endDate(attendance.getEndDate() != null ? attendance.getEndDate().format(formatter) : null)
                                .date(attendance.getDate() != null ? attendance.getDate() : null)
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

//    @Override
//    public byte[] getEmployeeExcel(Integer petrolPumpId, String fromDate, String toDate) {
//        try {
//            if (petrolPumpId == null || fromDate == null || toDate == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//            LocalDateTime fromDateTime = LocalDate.parse(fromDate, formatter).atStartOfDay();
//            LocalDateTime toDateTime = LocalDate.parse(toDate, formatter).atTime(LocalTime.MAX);
//
//            List<AttendanceDetailsExcelResponse> responses =
//                    attendanceDetailsRepository.findByPetrolPumpIdAndStartDateAndToDate(petrolPumpId, fromDateTime, toDateTime);
//
//            if (CollectionUtils.isEmpty(responses)){
//                throw new RuntimeException(EfuelConstants.NO_ATTENDANCE_DATA_FOUND_FOR_THE_GIVEN_DATE_REANGE);
//            }
//
//            Map<String, List<AttendanceDetailsExcelResponse>> groupedByDate =
//                    responses.stream().collect(Collectors.groupingBy(AttendanceDetailsExcelResponse::getDate));
//
//            try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
//                Sheet sheet = workbook.createSheet("Employee Attendance");
//                Row headerRow = sheet.createRow(0);
//                String[] headers = {"Date", "Status", "Start Time", "End Time", "Employee Name", "Designation"};
//                for (int i = 0; i < headers.length; i++) {
//                    Cell cell = headerRow.createCell(i);
//                    cell.setCellValue(headers[i]);
//                }
//
//                int rowNum = 1;
//
//                for (Map.Entry<String, List<AttendanceDetailsExcelResponse>> entry : groupedByDate.entrySet()) {
//                    String date = entry.getKey();
//                    List<AttendanceDetailsExcelResponse> list = entry.getValue();
//
//                    for (AttendanceDetailsExcelResponse item : list) {
//                        Row row = sheet.createRow(rowNum++);
//                        row.createCell(0).setCellValue(date);
//                        row.createCell(1).setCellValue(item.getStatus());
//                        row.createCell(2).setCellValue(item.getStartDate() != null ? item.getStartDate().toString() : "");
//                        row.createCell(3).setCellValue(item.getEndDate() != null ? item.getEndDate().toString() : "");
//                        row.createCell(4).setCellValue(item.getFullName());
//                        row.createCell(5).setCellValue(item.getDesignation());
//                    }
//                }
//
//                // Autosize columns
//                for (int i = 0; i < headers.length; i++) {
//                    sheet.autoSizeColumn(i);
//                }
//
//                workbook.write(out);
//                return out.toByteArray();
//
//            } catch (IOException e) {
//                log.error("Error writing Excel: {}", e.getMessage());
//                throw new RuntimeException("Error generating Excel file", e);
//            }
//
//        } catch (Exception e) {
//            log.error("Error on generating employee excel report: {}", e.getMessage());
//            throw e;
//        }
//    }

//    @Override
//    public byte[] getEmployeeExcel(Integer petrolPumpId, String fromDate, String toDate) throws IOException {
//        try {
//            if (petrolPumpId == null || fromDate == null || toDate == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//            LocalDateTime fromDateTime = LocalDate.parse(fromDate, formatter).atStartOfDay();
//            LocalDateTime toDateTime = LocalDate.parse(toDate, formatter).atTime(LocalTime.MAX);
//
//            List<AttendanceDetailsExcelResponse> responses =
//                    attendanceDetailsRepository.findByPetrolPumpIdAndStartDateAndToDate(
//                            petrolPumpId, fromDateTime, toDateTime);
//
//            System.err.println(responses.size());
//
//            if (CollectionUtils.isEmpty(responses)) {
//                throw new RuntimeException(EfuelConstants.NO_ATTENDANCE_DATA_FOUND_FOR_THE_GIVEN_DATE_REANGE);
//            }
//
//            Workbook workbook = new XSSFWorkbook();
//            ByteArrayOutputStream out = new ByteArrayOutputStream();
//            Sheet sheet = workbook.createSheet("Employee Attendance");
//
//            // ✅ Header row
//            Row headerRow = sheet.createRow(0);
//            String[] headers = {
//                    "Date", "Status", "Start Time", "End Time", "Employee Name", "Designation"
//            };
//            for (int i = 0; i < headers.length; i++) {
//                Cell cell = headerRow.createCell(i);
//                cell.setCellValue(headers[i]);
//            }
//
//            int rowNum = 1;
//
//            // ✅ Write data directly (no grouping!)
//            for (AttendanceDetailsExcelResponse item : responses) {
//                Row row = sheet.createRow(rowNum++);
//                row.createCell(0).setCellValue(item.getDate());
//                row.createCell(1).setCellValue(item.getStatus());
//                row.createCell(2).setCellValue(item.getStartDate() != null ? item.getStartDate().toString() : "");
//                row.createCell(3).setCellValue(item.getEndDate() != null ? item.getEndDate().toString() : "");
//                row.createCell(4).setCellValue(item.getFullName());
//                row.createCell(5).setCellValue(item.getDesignation());
//            }
//
//            // ✅ Autosize columns
//            for (int i = 0; i < headers.length; i++) {
//                sheet.autoSizeColumn(i);
//            }
//
//            workbook.write(out);
//            return out.toByteArray();
//
//        } catch (Exception e) {
//            log.error("Error on generating employee excel report: {}", e.getMessage());
//            throw e;
//        }
//    }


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


//    @Override
//    public Map<String, Object> sendOtp(String emailId) {
//        try {
//            if (emailId == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//            User user = userRepository.findByEmailId(emailId).orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));
//            String otp = EfuelUtil.generateNumericOTP();
//            String subject = "Otp for forgot password";
//            String body = "This is your 4 digit otp : " + otp + " for forgot password. \n otp is valid for 5 min.";
//            Boolean isMailSend = mailHelper.sendEmailForOtp(emailId, subject, body);
//            if (isMailSend) {
//                LocalDateTime otpExpireTime = LocalDateTime.now().plusMinutes(5);
//                Map<String, Object> otpData = new HashMap<>();
//                otpData.put("otp", otp);
//                otpData.put("expiresAt", otpExpireTime);
//                storedOpt.put(emailId, otpData);
//                return Map.of(EfuelConstants.MESSAGE, "We have sent a 4-digit otp to your email " + emailId, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//            }
//            return Map.of(EfuelConstants.MESSAGE, "otp send failed", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//        } catch (Exception e) {
//            log.error("Error on sending otp to email: {}", e.getMessage());
//            throw e;
//        }
//    }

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
//            NotificationForLogout(input.getUserId());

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


//        public Map<String, Object> sendOtp(String mobileNumber) {
//            if (mobileNumber == null || mobileNumber.trim().isEmpty()) {
//                throw new RuntimeException("Mobile number must not be empty");
//            }
//
//            String sessionId = smsSenderHelper.sendOtp(mobileNumber);
//            return Map.of(
//                    "message", "OTP sent successfully",
//                    "sessionId", sessionId
//            );
//        }
//    }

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


}



