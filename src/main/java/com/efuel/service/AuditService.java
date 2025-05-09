package com.efuel.service;

import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@Service
public interface AuditService {

    Map<String, Object> getAllAuditType();

    Map<String, Object> createAudit(String auditDetails, MultipartFile file) throws Exception;

    Map<String, Object> getAllDateOfAudit(Integer petrolPumpId, String auditReportType);

    Map<String, Object> getAuditDetails(String date, Integer petrolPumpId, String auditReportType);

    Map<String, Object> editAuditDetails(String auditDetails, MultipartFile file) throws Exception;

}
