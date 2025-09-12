package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.response.*;
import com.efuel.service.ShiftService;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.ByteArrayInputStream;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/efuel/shift")
@Slf4j
@RequiredArgsConstructor
public class ShiftController {

    private final ShiftService shiftService;
    private final ObjectMapper objectMapper;

    /*
    In this end-point, when shift starts employee will take the selfie and he will upload and during this i am storing the location
    also in the database. I this api only it will handle the situation of both shift start and shift end.
     */
    @PostMapping(value = "/shift", consumes = {MediaType.MULTIPART_FORM_DATA_VALUE, MediaType.APPLICATION_JSON_VALUE})
    public ResponseEntity<?> handleShift(
            @RequestPart("shift") String shiftRequestInput,
            @RequestPart(value = "shiftSelfie", required = false) MultipartFile shiftSelfie) {
        try {
            ShiftRequestInput shiftRequest = objectMapper.readValue(shiftRequestInput, ShiftRequestInput.class);

            if (!EfuelConstants.START.equalsIgnoreCase(shiftRequest.getAction()) &&
                    !EfuelConstants.END.equalsIgnoreCase(shiftRequest.getAction())) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Invalid action type! Use 'START' or 'END'."));
            }

            String response;
            if (EfuelConstants.START.equalsIgnoreCase(shiftRequest.getAction())) {
                response = shiftService.startShift(shiftRequest, shiftSelfie);
            } else {
                response = shiftService.endShift(shiftRequest, shiftSelfie);
            }

            return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, response));
        } catch (ResponseStatusException ex) {
            return ResponseEntity.status(ex.getStatusCode())
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, ex.getReason()));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.PRECONDITION_FAILED)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, "Failed to process action: " + e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE,  e.getMessage()));
        }
    }



   /*
   This API is used to apply the leave request,for the particular user.
   */

    @PostMapping("/leave")
    public ResponseEntity<?> requestLeave(@RequestBody LeaveInput leaveInput) {
        try {
            shiftService.requestLeave(leaveInput);
            return ResponseEntity.ok(Collections.singletonMap("message", "You successfully applied for leave."));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Collections.singletonMap("error", e.getMessage()));
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to process leave request: " + e.getMessage()));
        }
    }


    @PutMapping("/leaveapprove")
    public ResponseEntity<?> approveLeave(@RequestParam Integer leaveId, @RequestParam Integer adminId, @RequestParam boolean approve, @RequestParam(required = false) String remarks) {
        try {
            shiftService.approveLeave(leaveId, adminId, approve, remarks);
            return ResponseEntity.ok(Collections.singletonMap("message", "Leave " + (approve ? "approved" : "rejected") + " successfully."));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Collections.singletonMap("error", e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to process approval: " + e.getMessage()));
        }
    }




    /*
   This API will help to delete the Leave by Id.
    */
    @DeleteMapping("/leave")
    public ResponseEntity<?> deleteLeave(@RequestParam(required = false) Integer leaveId,
                                         @RequestParam(required = false) Integer userId) {
        try {
            if (leaveId != null) {
                shiftService.deleteByLeaveId(leaveId);
                return ResponseEntity.ok(Collections.singletonMap("message", "Leave record deleted successfully!"));
            } else if (userId != null) {
                shiftService.deleteByUserId(userId);
                return ResponseEntity.ok(Collections.singletonMap("message", "Leave records deleted successfully! "));
            } else {
                throw new IllegalArgumentException("Either leaveId or userId must be provided.");
            }
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Error deleting leave record: " + e.getMessage()));
        }
    }

    /*
    Fetch the shift details by userId, startDate and endDate.
     */
    @GetMapping("/present")
    public ResponseEntity<?> getShiftDetails(
            @RequestParam Integer userId,
            @RequestParam String startDate,
            @RequestParam(required = false) String endDate) {
        try {
            List<ShiftResponse> response = shiftService.getShiftDetailsByDate(userId, startDate);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to fetch shift details: " + e.getMessage()));
        }
    }

    /*
    Fetch the leave details by userId,startDate,endDate and status
    */
    @GetMapping("leavesbystatus")
    public ResponseEntity<List<LeaveResponse>> getLeavesByStatuses(
            @RequestParam Integer userId,
            @RequestParam @DateTimeFormat(pattern = "dd-MM-yyyy") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "dd-MM-yyyy") LocalDate endDate,
            @RequestParam String status) {

        log.info("Fetching leaves with parameters: userId={}, startDate={}, endDate={}, status={}", userId, startDate, endDate, status);

        List<LeaveResponse> leaves = shiftService.getLeaves(userId, startDate, endDate, status);

        if (leaves.isEmpty()) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.emptyList());
        }
        return ResponseEntity.ok(leaves);
    }


    /*
    To show the list of attendance, Even for filter by userId, status and month
     */
    @GetMapping("/attendance")
    public ResponseEntity<?> getAttendanceDetails(
            @RequestParam Integer userId,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String month) {
        try {
            List<AttendanceDetailsResponse> response = shiftService.getAttendanceDetails(userId, status, month);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to fetch attendance details: " + e.getMessage()));
        }
    }

    @PutMapping("/updateleave")
    public ResponseEntity<?> updateLeave(@RequestParam Integer leaveId, @RequestBody LeaveInput leaveInput) {
        try {
            shiftService.updateByLeaveId(leaveId, leaveInput);
            return ResponseEntity.ok(Collections.singletonMap("message", "Leave record updated successfully!"));
        } catch (ResponseStatusException e) {
            return ResponseEntity.status(e.getStatusCode())
                    .body(Collections.singletonMap("error", e.getReason()));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Error updating leave record: " + e.getMessage()));
        }
    }

    @GetMapping("/getpendingleavesandfuelapproval")
    public ResponseEntity<CombinedPendingRequestsResponse> getPendingLeaveRequests(@RequestParam Integer petrolPumpId) {
        CombinedPendingRequestsResponse pendingLeaveRequests = shiftService.getPendingLeaveRequestsAndFuelUpdateRequest(petrolPumpId);
        return ResponseEntity.ok(pendingLeaveRequests);
    }

    @GetMapping("/dropdown")
    public ResponseEntity<?> getDropdownValues(@RequestParam(required = false) String key,
                                               @RequestParam Integer petrolPumpId) {
        try {
            Map<String, Object> values = shiftService.getValuesByKey(key, petrolPumpId);
            log.info("Retrieved values: " + values);
            return ResponseEntity.ok(values);
        } catch (RuntimeException e) {
            log.info("Error: " + e.getMessage());
            return ResponseEntity.badRequest().body(Collections.singletonMap("error", e.getMessage()));
        }
    }



    @GetMapping("/advancesalaryexcel")
    public ResponseEntity<?> downloadAdvanceSalaryReport(
            @RequestParam Integer petrolPumpId,
            @RequestParam String fromDate,
            @RequestParam String toDate
    ) throws Exception {
        try {
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

            LocalDateTime startDateTime = LocalDate.parse(fromDate, formatter).atStartOfDay();
            LocalDateTime endDateTime = LocalDate.parse(toDate, formatter).atTime(23, 59, 59);

            ByteArrayInputStream in = shiftService.generateAdvanceSalaryExcel(petrolPumpId, startDateTime, endDateTime);

            HttpHeaders headers = new HttpHeaders();
            headers.add("Content-Disposition", "attachment; filename=advance_salary_report.xlsx");

            return ResponseEntity.ok()
                    .headers(headers)
                    .contentType(MediaType.APPLICATION_OCTET_STREAM)
                    .body(in.readAllBytes());
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_ADVANCE_SALARY_RECORDS_FOUND_FOR_THE_GIVEN_DATE_RANGE)){
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/personalattendance")
    public ResponseEntity<?> getPersonalAttendanceDetails(@RequestParam Integer userId, @RequestParam Integer year, @RequestParam String month) {
        try {
            Map<String, Object> values = shiftService.getUserAttendanceStatusByMonth(userId, year, month);
            return ResponseEntity.ok(values);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



}
