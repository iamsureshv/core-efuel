package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.AuditInput;
import com.efuel.service.AuditService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.util.Collections;
import java.util.Map;

@RestController
@RequestMapping("/efuel/audit")
@RequiredArgsConstructor
public class AuditController {

    private final AuditService auditService;

    @GetMapping("/types")
    public ResponseEntity<?> getAllAuditType(@RequestParam Integer petrolPumpId){
        try {
            Map<String,Object> response = auditService.getAllAuditType(petrolPumpId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        }
    }

    @PostMapping("/addnewauditreporttype")
    public ResponseEntity<?> addNewAuditReportType(@RequestBody AuditInput auditInput) {
        try {
            Map<String,Object> response = auditService.addCustomAuditTypeReportName(auditInput);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CUSTOM_REPORT_TYPE_ALREADY_AVAILABLE_FOR_THIS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PutMapping("/editcustomreport")
    public ResponseEntity<?> editCustomReport(@RequestBody AuditInput auditInput) {
        try {
            Map<String,Object> response = auditService.editCustomAuditTypeReportName(auditInput);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.REPORT_NAME_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CUSTOM_REPORT_TYPE_ALREADY_AVAILABLE_FOR_THIS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PostMapping("/createaudit")
    public ResponseEntity<?> createAudit(@RequestPart String auditDetails, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String,Object> response = auditService.createAudit(auditDetails, file);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/getallauditdate")
    public ResponseEntity<?> getAllAuditDate(@RequestParam Integer petrolPumpId, @RequestParam String auditReportType){
        try {
            Map<String,Object> response = auditService.getAllDateOfAudit(petrolPumpId, auditReportType);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/getauditdetails")
    public ResponseEntity<?> getAuditDetails(@RequestParam Integer petrolPumpId, @RequestParam String date, @RequestParam String auditReportType){
        try {
            Map<String,Object> response = auditService.getAuditDetails(date, petrolPumpId, auditReportType);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @PutMapping("/editaudit")
    public ResponseEntity<?> editAudit(@RequestPart String auditDetails, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String,Object> response = auditService.editAuditDetails(auditDetails, file);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @DeleteMapping("/deleteauditreporttype")
    public ResponseEntity<?> deleteAudit(@RequestParam Integer customReportId) throws Exception {
        try {
            Map<String,Object> response = auditService.deleteAuditReportType(customReportId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase("No audit is found")) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/downloadAuditFile")
    public ResponseEntity<?> downloadAuditFile(@RequestParam Integer auditId) {
        Map<String, Object> response = auditService.downloadAuditReportFile(auditId);

        String status = response.get(EfuelConstants.STATUS).toString();
        String message = (String) response.get(EfuelConstants.MESSAGE);

        // Handle failure or missing audit
        if (status != EfuelConstants.STATUS_SUCCESS) {
            return ResponseEntity.ok(Map.of(
                    EfuelConstants.STATUS, status,
                    EfuelConstants.MESSAGE, message
            ));
        }

        // Extract file data and file name
        byte[] fileData = (byte[]) response.get("file_data");
        String fileName = (String) response.get("file_name");
        System.err.println("Downloading file: " + fileName +" fileData length: " + (fileData != null ? fileData.length : "null"));

        if (fileData == null || fileData.length == 0) {
            return ResponseEntity.ok(Map.of(
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS,
                    EfuelConstants.MESSAGE, "File not found or empty."
            ));
        }

        // Always force download — use octet-stream
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + fileName + "\"")
                .header(HttpHeaders.CACHE_CONTROL, "no-cache, no-store, must-revalidate")
                .header("Pragma", "no-cache")
                .header("Expires", "0")
                .body(fileData);
    }

}
