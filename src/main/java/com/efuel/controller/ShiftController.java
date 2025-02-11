package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ShiftRequestInput;
import com.efuel.response.ShiftResponse;
import com.efuel.service.ShiftService;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/efuel")
@Slf4j
@RequiredArgsConstructor
public class ShiftController {

    private final ShiftService shiftService;
    private final ObjectMapper objectMapper;
    private final Map<String, String> response = new HashMap<>();

    /*
    In this end-point, when shift starts employee will take the selfie and he will upload and during this i am storing the location
    also in the database. I this api only it will handle the situation of both shift start and shift end.Along with if employee wants to
    apply the leave request, this API will handle.
     */

    @PostMapping(value = "/Shift", consumes = {MediaType.MULTIPART_FORM_DATA_VALUE, MediaType.APPLICATION_JSON_VALUE})
    public ResponseEntity<?> handleShift(
            @RequestPart("shift") String shiftRequestInput,
            @RequestPart(value = "shiftSelfie", required = false) MultipartFile shiftSelfie) {
        try {
            ShiftRequestInput shiftRequest = objectMapper.readValue(shiftRequestInput, ShiftRequestInput.class);

            if (!List.of(EfuelConstants.PRESENT, EfuelConstants.ABSENT, EfuelConstants.LEAVE).contains(shiftRequest.getStatus().toUpperCase())) {
                return ResponseEntity.badRequest().body(Collections.singletonMap("error", "Invalid status. Use 'PRESENT', 'ABSENT', or 'LEAVE'"));
            }

            ShiftResponse response;
            if (EfuelConstants.START.equalsIgnoreCase(shiftRequest.getAction())) {
                response = shiftService.startShift(shiftRequest, shiftSelfie);
            } else if (EfuelConstants.END.equalsIgnoreCase(shiftRequest.getAction())) {
                response = shiftService.endShift(shiftRequest, shiftSelfie);
            } else if (EfuelConstants.LEAVE.equalsIgnoreCase(shiftRequest.getAction())) {
                response = shiftService.requestLeave(shiftRequest);
            } else {
                throw new Exception("Invalid action type!");
            }

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to process action: " + e.getMessage()));
        }
    }

    /*
    This API will help to fetch the shift record by Id.
     */
    @GetMapping("/getById")
    public ResponseEntity<?> getShiftsById(@RequestParam Integer id) {
        try {
            List<ShiftResponse> shiftResponses = shiftService.getShiftsById(id);
            return ResponseEntity.ok(shiftResponses);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Error fetching shifts: " + e.getMessage()));
        }
    }
    /*
    This API will help to delete th shift by Id.
     */
    @PostMapping("/deleteById")
    public ResponseEntity<?> deleteByShiftId(@RequestParam Integer id) {
        try {
            shiftService.deleteByShiftId(id);
            return ResponseEntity.ok(Collections.singletonMap("message", "Shift record deleted  successfully!"));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Error marking shift as inactive: " + e.getMessage()));
        }
    }



    @GetMapping("/shifts")
    public ResponseEntity<?> getShiftsByMonthAndStatus(
            @RequestParam(required = false) String month,
            @RequestParam(required = false) String status) {
        try {
            List<ShiftResponse> shiftResponses = shiftService.getShiftsByMonthAndStatus(month, status);
            return ResponseEntity.ok(shiftResponses);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Error fetching shifts: " + e.getMessage()));
        }
    }



}
