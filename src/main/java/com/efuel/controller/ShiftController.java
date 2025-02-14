package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.response.LeaveResponse;
import com.efuel.response.ShiftResponse;
import com.efuel.response.UserShiftDetailsResponse;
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
import java.util.List;

@RestController
@RequestMapping("/efuel")
@Slf4j
@RequiredArgsConstructor
public class ShiftController {

    private final ShiftService shiftService;
    private final ObjectMapper objectMapper;
    /*
    In this end-point, when shift starts employee will take the selfie and he will upload and during this i am storing the location
    also in the database. I this api only it will handle the situation of both shift start and shift end.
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
            } else {
                throw new Exception("Invalid action type!");
            }

            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e){
         return ResponseEntity.status(HttpStatus.PRECONDITION_FAILED).body(Collections.singletonMap("error","Failed to process action: "+e.getMessage()));
        }
        catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to process action: " + e.getMessage()));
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
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to process leave request: " + e.getMessage()));
        }
    }

    /*
   This API will help to delete th Leave by Id.
    */
    @DeleteMapping("/leave")
    public ResponseEntity<?> deleteByUserId(@RequestParam Integer id) {
        try {
            shiftService.deleteByUserId(id);
            return ResponseEntity.ok(Collections.singletonMap("message", " Your Leave record deleted successfully! "+id));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Error marking shift as inactive: " + e.getMessage()));
        }
    }

    /*
    Fetch the shift details by user Id, status and month.
     */
    @GetMapping("/shiftDetails")
    public ResponseEntity<?> getUserShiftDetails(
            @RequestParam Integer userId,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String month) {
        try {
            UserShiftDetailsResponse response = shiftService.getUserShiftDetails(userId, status, month);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", "Failed to fetch user shift details: " + e.getMessage()));
        }
    }
}
