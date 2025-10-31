package com.efuel.service;

import com.efuel.input.AuditInput;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@Service
public interface AuditService {

    Map<String, Object> getAllAuditType(Integer petrolPumpId);

    Map<String,Object> addCustomAuditTypeReportName(AuditInput auditInput);

    Map<String, Object> editCustomAuditTypeReportName(AuditInput auditInput);

    Map<String, Object> createAudit(String auditDetails, MultipartFile file) throws Exception;

    Map<String, Object> getAllDateOfAudit(Integer petrolPumpId, String auditReportType);

    Map<String, Object> getAuditDetails(String date, Integer petrolPumpId, String auditReportType);

    Map<String, Object> editAuditDetails(String auditDetails, MultipartFile file) throws Exception;

    Map<String, Object> deleteAuditReportType(Integer auditId);

    Map<String, Object> downloadAuditReportFile(Integer auditId);

}
