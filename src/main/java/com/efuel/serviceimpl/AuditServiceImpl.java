package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.AuditInput;
import com.efuel.model.Audit;
import com.efuel.model.AuditReportsTypes;
import com.efuel.repository.AuditRepository;
import com.efuel.response.AuditResponse;
import com.efuel.service.AuditService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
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

    @Override
    public Map<String,Object> getAllAuditType() {
        try {

            List<String> auditTypeList = Arrays.stream(AuditReportsTypes.values())
                    .map(AuditReportsTypes::toString)
                    .toList();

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
    public Map<String, Object> createAudit(String auditDetails, MultipartFile file) throws Exception {
        try {
            AuditInput input = EfuelUtil.convertToJson(auditDetails, AuditInput.class);

            if (isAValidDhurvaInput(file, input)){
                String auditDocName =  uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0);
                Audit audit = new Audit();
                switch (input.getAuditReportType()){
                    case "Dhurva Audit", "Sales Officer Inspection", "DU Maintenance Report", "Electrical Audit Report":
                        audit = Audit.builder()
                                .auditRemark(input.getAuditRemark())
                                .auditDocName(auditDocName)
                                .date(input.getDate())
                                .auditType(input.getAuditReportType())
                                .petrolPumpId(input.getPetrolPumpId())
                                .build();
                        auditRepository.save(audit);
                        return Map.of(EfuelConstants.MESSAGE, "Submission successfull, The "+ input.getAuditReportType()+ " audit been uploaded", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                    case "Monthly GST Certificate", "Monthly TDS Certificate", "Income Tax Forms and Receipt","Yearly Professional Tax":
                        audit = Audit.builder()
                                .auditDocName(auditDocName)
                                .date(input.getDate())
                                .auditType(input.getAuditReportType())
                                .petrolPumpId(input.getPetrolPumpId())
                                .build();
                        auditRepository.save(audit);
                        return Map.of(EfuelConstants.MESSAGE, "Submission successfull, The "+ input.getAuditReportType()+ " audit been uploaded", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

                    case "Other":
                        audit = Audit.builder()
                                .auditType(input.getAuditReportType())
                                .auditRemark(input.getAuditRemark())
                                .auditDocName(auditDocName)
                                .date(input.getDate())
                                .petrolPumpId(input.getPetrolPumpId())
                                .build();
                        auditRepository.save(audit);
                        return Map.of(EfuelConstants.MESSAGE, "Submission successfull, The "+ input.getAuditReportType()+ " audit been uploaded", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                    default:
                        throw new RuntimeException("Please provide a valid audit report type");
                }

            }
            throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
        } catch (Exception e) {
            log.error("Error on creating dhurva audit: {}", e.getMessage());
            throw e;
        }
    }


    @Override
    public Map<String, Object> getAllDateOfAudit(Integer petrolPumpId, String auditReportType) {
        try {
            if (petrolPumpId == null || auditReportType == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Set<String> dates = auditRepository.findDatesByPetrolPumpId(petrolPumpId, auditReportType);
            if (dates == null || dates.isEmpty()){
                return Map.of(EfuelConstants.MESSAGE, "No Druva audit details found please add too view", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            }
            return EfuelUtil.buildMonthDateListSlashPattern(dates);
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
            AuditResponse auditResponse = auditRepository.getDhurvAuditResponse(petrolPumpId, date, auditReportType);
            if (auditResponse != null){
                String base64Image  = retrieveImageHelper.getDecryptedImageAsBase64(auditResponse.getAuditDocName());
                auditResponse.setBase64Image(base64Image);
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
                Audit audit = auditRepository.findById(input.getId()).orElseThrow(()-> new RuntimeException("No audit dhurva audit is found"));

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


    private static boolean isAValidDhurvaInput(MultipartFile file, AuditInput input) {
        return input != null
                && input.getDate() != null
                && input.getPetrolPumpId() != null
                && file != null
                && input.getAuditReportType() != null
                && !file.isEmpty();
    }
}
