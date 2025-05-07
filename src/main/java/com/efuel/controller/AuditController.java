package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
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
    public ResponseEntity<?> getAllAuditType(){
        try {
            Map<String,Object> response = auditService.getAllAuditType();
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        }
    }


    @PostMapping("/createaudit")
    public ResponseEntity<?> createDhurvaAudit(@RequestPart String dhurvaAuditData, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String,Object> response = auditService.createAudit(dhurvaAuditData, file);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/gatallauditdate")
    public ResponseEntity<?> getAllDhurvAuditDate(@RequestParam Integer petrolPumpId, @RequestParam String auditReportType){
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


    @GetMapping("/gatauditdetails")
    public ResponseEntity<?> getAllDhurvAuditDetails(@RequestParam Integer petrolPumpId, @RequestParam String date, @RequestParam String auditReportType){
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
    public ResponseEntity<?> editAudit(@RequestPart String dhurvaAuditData, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String,Object> response = auditService.editAuditDetails(dhurvaAuditData, file);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

}
