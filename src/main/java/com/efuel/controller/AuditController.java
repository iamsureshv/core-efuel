package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.AuditInput;
import com.efuel.model.AuditReportsTypes;
import com.efuel.service.AuditService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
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

}
