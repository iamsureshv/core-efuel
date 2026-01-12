package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.FileHelper;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.AuditInput;
import com.efuel.model.Audit;
import com.efuel.model.AuditReportsTypes;
import com.efuel.model.CustomAuditReportType;
import com.efuel.repository.AuditRepository;
import com.efuel.repository.CustomAuditTypeNameRepository;
import com.efuel.response.AuditResponse;
import com.efuel.service.AuditService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.*;

@Slf4j
@Service
@RequiredArgsConstructor
public class AuditServiceImpl implements AuditService {

    @Value("${shift.upload.path}")
    private String imagePath;

    private final UploadImageHelper uploadImageHelper;
    private final RetrieveImageHelper retrieveImageHelper;
    private final AuditRepository auditRepository;
    private final CustomAuditTypeNameRepository customAuditTypeNameRepository;
    private final FileHelper fileHelper;

    @Override
    public Map<String,Object> getAllAuditType(Integer petrolPumpId) {
        try {

            List<String> auditTypeList = new ArrayList<>(Arrays.stream(AuditReportsTypes.values())
                    .map(AuditReportsTypes::toString)
                    .toList());

            List<String> customAuditNames = customAuditTypeNameRepository.findReportNameByPetrolPumpId(petrolPumpId);
            if (CollectionUtils.isNotEmpty(customAuditNames)){
                auditTypeList.addAll(customAuditNames);
            }
            if (CollectionUtils.isNotEmpty(auditTypeList)){
                return Map.of(EfuelConstants.MESSAGE, "All audit report type", "audit_Report_type_list", auditTypeList, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }else {
                return Map.of(EfuelConstants.MESSAGE, "No audit report type available", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

            }

        } catch (Exception e) {
            log.error("Error on getting audit type: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> addCustomAuditTypeReportName(AuditInput auditInput) {
        try {
            if (auditInput == null || auditInput.getAuditReportType() == null || auditInput.getPetrolPumpId() == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            CustomAuditReportType customAuditReportType = customAuditTypeNameRepository.findByPetrolPumpIdAndReportName(auditInput.getPetrolPumpId(), auditInput.getAuditReportType());
            if (customAuditReportType != null){
                throw new RuntimeException(EfuelConstants.CUSTOM_REPORT_TYPE_ALREADY_AVAILABLE_FOR_THIS +auditInput.getAuditReportType());
            }
            CustomAuditReportType newCustomAuditReportType = CustomAuditReportType.builder()
                    .reportName(auditInput.getAuditReportType())
                    .petrolPumpId(auditInput.getPetrolPumpId())
                    .build();
            customAuditTypeNameRepository.save(newCustomAuditReportType);
            return Map.of(EfuelConstants.MESSAGE, "Audit report name added successfully.", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on adding audit report name: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> editCustomAuditTypeReportName(AuditInput auditInput) {
        try {
            if (auditInput.getId() == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            CustomAuditReportType customAuditReportType = customAuditTypeNameRepository.findById(auditInput.getId()).orElseThrow(()-> new RuntimeException(EfuelConstants.REPORT_NAME_NOT_FOUND));
            if (customAuditReportType.getReportName().equalsIgnoreCase(auditInput.getAuditReportType())){
                throw new RuntimeException(EfuelConstants.CUSTOM_REPORT_TYPE_ALREADY_AVAILABLE_FOR_THIS +auditInput.getAuditReportType());
            }
            customAuditReportType.setReportName(auditInput.getAuditReportType());
            customAuditTypeNameRepository.save(customAuditReportType);
            return Map.of(EfuelConstants.MESSAGE, "Audit report name updated successfully.", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on editing audit report name: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> createAudit(String auditDetails, MultipartFile file) throws Exception {
        try {
            AuditInput input = EfuelUtil.convertToJson(auditDetails, AuditInput.class);

            if (!isAValidAuditInput(file, input)) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            String auditType = input.getAuditReportType();
            String auditDocName = uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0);
            Set<String> fixedTypesWithRemarks = Set.of(
                    "Dhurva Audit", "Sales Officer Inspection", "DU Maintenance Report", "Electrical Audit Report"
            );

            Set<String> fixedTypesWithoutRemarks = Set.of(
                    "Monthly GST Certificate", "Monthly TDS Certificate",
                    "Income Tax Forms and Receipt", "Yearly Professional Tax"
            );

            boolean isValidFixedType = fixedTypesWithRemarks.contains(auditType) || fixedTypesWithoutRemarks.contains(auditType);
            boolean isValidCustomType = customAuditTypeNameRepository.existsByReportNameAndPetrolPumpId(auditType, input.getPetrolPumpId());

            if (!isValidFixedType && !isValidCustomType) {
                throw new RuntimeException("Invalid audit report type: " + auditType);
            }

            Audit oldAudit = auditRepository.findByPetrolPumpIdAndAuditTypeAndDate(
                    input.getPetrolPumpId(), auditType,
                    EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10).replace("-","/")
            );
            if (oldAudit != null){
                return Map.of(EfuelConstants.MESSAGE, "An audit of type " + auditType + " already exists for today. Please edit the existing audit if you want to make changes.",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }

            Audit.AuditBuilder auditBuilder = Audit.builder()
                    .auditDocName(auditDocName)
                    .date(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10).replace("-","/"))
                    .auditType(auditType)
                    .petrolPumpId(input.getPetrolPumpId());

            if (fixedTypesWithRemarks.contains(auditType) || isValidCustomType) {
                auditBuilder.auditRemark(input.getAuditRemark());
            }

            auditRepository.save(auditBuilder.build());

            return Map.of(
                    EfuelConstants.MESSAGE, "Submission successful the " + auditType + " audit has been uploaded",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );

        } catch (Exception e) {
            log.error("Error on creating audit: {}", e.getMessage(), e);
            throw e;
        }
    }


    @Override
    public Map<String, Object> getAllDateOfAudit(Integer petrolPumpId, String auditReportType) {
        try {
            Set<String> dates = auditRepository.findDatesByPetrolPumpId(petrolPumpId, auditReportType);
            CustomAuditReportType customAuditReportType = customAuditTypeNameRepository
                    .findByPetrolPumpIdAndReportName(petrolPumpId, auditReportType);

            Map<String, Object> response = new HashMap<>();
            response.put(EfuelConstants.STATUS, EfuelConstants.SUCCESS);
            response.put(EfuelConstants.MESSAGE, "Audit report type with date");

            if (customAuditReportType != null) {
                response.put("audit_data", customAuditReportType);
            }

            if (dates != null && !dates.isEmpty()) {
                response.put("datemonthlist", EfuelUtil.buildMonthDateListSlashPattern(dates));
            }
            return response;
        } catch (Exception e) {
            log.error("Error on getting dates: {}", e.getMessage());
            throw e;
        }

    }

    @Override
    public Map<String, Object> getAuditDetails(String date, Integer petrolPumpId, String auditReportType) {
        try {
            if (date == null || petrolPumpId == null || auditReportType == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            AuditResponse auditResponse = auditRepository.getAuditResponse(petrolPumpId, date, auditReportType);
            if (auditResponse != null){
                return Map.of(EfuelConstants.MESSAGE, "audit details", "audit_data", auditResponse, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return Map.of(EfuelConstants.MESSAGE, "audit details not found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    @Override
    public Map<String, Object> editAuditDetails(String auditDetails, MultipartFile file) throws Exception {
        try {
            AuditInput input = EfuelUtil.convertToJson(auditDetails, AuditInput.class);
            if (input != null && input.getId() != null){
                Audit audit = auditRepository.findById(input.getId()).orElseThrow(()-> new RuntimeException("No audit is found"));

                Optional.ofNullable(input.getAuditRemark()).ifPresent(audit::setAuditRemark);
                Optional.ofNullable(input.getAuditReportType()).ifPresent(audit::setAuditType);
                if (file != null && !file.isEmpty()){
                    EfuelUtil.deleteImageFromFileSystem(imagePath+audit.getAuditDocName());
                    audit.setAuditDocName(uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0));
                }

                auditRepository.save(audit);

                return Map.of(EfuelConstants.MESSAGE, "Audit report updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
        } catch (Exception e) {
            log.error("Error on updating audit details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> deleteAuditReportType(Integer customReportId) {
        try {
            if (customReportId == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            CustomAuditReportType customAuditReportType = customAuditTypeNameRepository.findById(customReportId).orElseThrow(()-> new RuntimeException("Audit report type not found"));
            customAuditTypeNameRepository.delete(customAuditReportType);
            return Map.of(EfuelConstants.MESSAGE,"Audit report type deleted successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on deleting audit report type : {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> downloadAuditReportFile(Integer auditId) {
        try {
            if (auditId == null){
                return Map.of(EfuelConstants.MESSAGE, "Please provide audit id", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            Optional<Audit> audit = auditRepository.findById(auditId);
            if (audit.isPresent()){
                Audit auditData = audit.get();
                byte[] fileData = null;
                try {
                    fileData = fileHelper.getFileAsBytes(auditData.getAuditDocName(), imagePath);
                    return Map.of(EfuelConstants.MESSAGE, "File downloaded successfully", "file_data", fileData, "file_name", auditData.getAuditDocName(), EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                } catch (IOException e) {
                    return Map.of(EfuelConstants.MESSAGE, "File not found or is empty.", EfuelConstants.STATUS, EfuelConstants.ERROR);
                }
            }
            return Map.of(EfuelConstants.MESSAGE, "Audit not found", EfuelConstants.STATUS, EfuelConstants.ERROR);
        } catch (Exception e) {
            e.printStackTrace();
            return Map.of(EfuelConstants.MESSAGE, "Error on downloading audit file: " + e.getMessage(), EfuelConstants.STATUS, EfuelConstants.ERROR);
        }
    }


    private static boolean isAValidAuditInput(MultipartFile file, AuditInput input) {
        return input != null
                && input.getPetrolPumpId() != null
                && file != null
                && input.getAuditReportType() != null
                && !file.isEmpty();
    }
}
