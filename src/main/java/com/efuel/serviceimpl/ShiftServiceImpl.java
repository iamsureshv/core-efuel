package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.model.Leaves;
import com.efuel.model.Location;
import com.efuel.model.Shift;
import com.efuel.repository.ShiftRepository;
import com.efuel.response.LeaveResponse;
import com.efuel.response.MultipleImageResponse;
import com.efuel.response.ShiftResponse;
import com.efuel.service.ShiftService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ShiftServiceImpl implements ShiftService {


    private final UploadImageHelper uploadImageHelper;
   private final RetrieveImageHelper retrieveImageHelper;
    private final ShiftRepository shiftRepository;
    private static final DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

    public ShiftResponse startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        Shift shift = new Shift();
        shift.setShiftStartTime(LocalDateTime.now().withSecond(0).withNano(0));
        shift.setStatus(shiftRequest.getStatus().toUpperCase());
        shift.setMonth(shiftRequest.getMonth());
        shift.setLeaves(new ArrayList<>());

        if (shiftRequest.getLocation() != null) {
            Location location = new Location();
            location.setLatitude(shiftRequest.getLocation().getLatitude());
            location.setLongitude(shiftRequest.getLocation().getLongitude());
            shift.setLocation(location);
        }

        if (shiftSelfie != null && !shiftSelfie.isEmpty()) {
            MultipleImageResponse response = uploadImageHelper.uploadImages(List.of(shiftSelfie));
            if (EfuelConstants.SUCCESS.equals(response.getStatus()) && !response.getFileNames().isEmpty()) {
                shift.setShiftStartSelfie(response.getFileNames().get(0));
                shift.setStartFileName(response.getFileNames().get(0));
            }

            byte[] imageBytes = shiftSelfie.getBytes();
            String encodedImage = Base64.getEncoder().encodeToString(imageBytes);
            shift.setShiftStartSelfie(encodedImage);
        }

        Shift savedShift = shiftRepository.save(shift);

        return createShiftResponse(savedShift, true); // True for shift start
    }


    public ShiftResponse endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        Shift shift = shiftRepository.findTopByStatusOrderByShiftStartTimeDesc(EfuelConstants.PRESENT);
        if (shift == null) {
            throw new Exception("No active shift found to update!");
        }

        shift.setShiftEndTime(LocalDateTime.now().withSecond(0).withNano(0));
        shift.setStatus(shiftRequest.getStatus().toUpperCase());

        if (shiftRequest.getLocation() != null) {
            Location location = new Location();
            location.setLatitude(shiftRequest.getLocation().getLatitude());
            location.setLongitude(shiftRequest.getLocation().getLongitude());
            shift.setLocation(location);
        }

        if (shiftSelfie != null && !shiftSelfie.isEmpty()) {
            MultipleImageResponse response = uploadImageHelper.uploadImages(List.of(shiftSelfie));
            if (EfuelConstants.SUCCESS.equals(response.getStatus()) && !response.getFileNames().isEmpty()) {
                shift.setShiftEndSelfie(response.getFileNames().get(0));
                shift.setEndFileName(response.getFileNames().get(0));
            }

            byte[] imageBytes = shiftSelfie.getBytes();
            String encodedImage = Base64.getEncoder().encodeToString(imageBytes);
            shift.setShiftEndSelfie(encodedImage);
        }

        Shift savedShift = shiftRepository.save(shift);

        // Call createShiftResponse with the flag set to false for shift end
        return createShiftResponse(savedShift, false);
    }

    public ShiftResponse requestLeave(ShiftRequestInput shiftRequest) throws Exception {
        if (shiftRequest == null) {
            throw new IllegalArgumentException("Shift request cannot be null.");
        }
        String status = shiftRequest.getStatus();
        System.out.println("Shift request status: " + status);
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be null or empty.");
        }

        if (EfuelConstants.LEAVE.equalsIgnoreCase(status) && shiftRequest.getLocation() != null) {
            throw new IllegalArgumentException("Location should not be provided for leave requests.");
        }

        if (EfuelConstants.LEAVE.equalsIgnoreCase(status)) {
            System.out.println("Processing leave request");

            List<LeaveResponse> leaveResponses = shiftRequest.getLeave().stream().map(leave -> new LeaveResponse(
                    leave.getLeaveType(),
                    leave.getStartTime(),
                    leave.getEndTime(),
                    leave.getPurpose()
            )).collect(Collectors.toList());

            return new ShiftResponse(
                    null,
                    null,
                    EfuelConstants.LEAVE,
                    shiftRequest.getMonth(),
                    null,
                    null,
                    null,
                    null,
                    null,
                    null,
                    leaveResponses
            );
        } else {
            System.out.println("Processing shift request");

            Shift shift = shiftRepository.findTopByStatusOrderByShiftStartTimeDesc(EfuelConstants.PRESENT);
            if (shift == null) {
                throw new Exception("Shift not found!");
            }

            List<LeaveInput> leaveRequests = shiftRequest.getLeave();
            for (LeaveInput leaveInput : leaveRequests) {
                Leaves leave = new Leaves();
                leave.setLeaveType(leaveInput.getLeaveType());
                leave.setStartTime(leaveInput.getStartTime());
                leave.setEndTime(leaveInput.getEndTime());
                leave.setPurpose(leaveInput.getPurpose());
                leave.setShift(shift);
                shift.getLeaves().add(leave);
            }

            Shift savedShift = shiftRepository.save(shift);

            return createShiftResponse(savedShift,true);
        }
    }


    private ShiftResponse createShiftResponse(Shift shift, boolean isStartShift) {
        List<LeaveResponse> leaveResponses = shift.getLeaves() != null ? shift.getLeaves().stream().map(leave -> new LeaveResponse(
                leave.getLeaveType(),
                leave.getStartTime(),
                leave.getEndTime(),
                leave.getPurpose()
        )).collect(Collectors.toList()) : new ArrayList<>();

        String shiftStartTime = null;
        String shiftEndTime = null;
        String shiftStartDay = null;
        String shiftEndDay = null;
        String shiftStartSelfie = null;
        String shiftEndSelfie = null;
        String latitude = null;
        String longitude = null;

        if (isStartShift) {
            shiftStartTime = shift.getShiftStartTime() != null ? shift.getShiftStartTime().format(formatter) : null;
            shiftStartDay = shift.getShiftStartTime() != null ? shift.getShiftStartTime().getDayOfWeek().toString() : null;
            shiftStartSelfie = shift.getShiftStartSelfie();
            if (shift.getLocation() != null) {
                latitude = shift.getLocation().getLatitude();
                longitude = shift.getLocation().getLongitude();
            }
        } else {
            shiftEndTime = shift.getShiftEndTime() != null ? shift.getShiftEndTime().format(formatter) : null;
            shiftEndDay = shift.getShiftEndTime() != null ? shift.getShiftEndTime().getDayOfWeek().toString() : null;
            shiftEndSelfie = shift.getShiftEndSelfie();
            if (shift.getLocation() != null) {
                latitude = shift.getLocation().getLatitude();
                longitude = shift.getLocation().getLongitude();
            }
        }

        return new ShiftResponse(
                shiftStartTime,
                shiftEndTime,
                shift.getStatus(),
                shift.getMonth(),
                shiftStartDay,
                shiftEndDay,
                shiftStartSelfie,
                shiftEndSelfie,
                latitude,
                longitude,
                leaveResponses
        );
    }


    @Override
    public List<ShiftResponse> getShiftsById(Integer id) {
        Optional<Shift> shiftOpt = shiftRepository.findById(id);
        if (shiftOpt.isEmpty()) {
            throw new RuntimeException("No shifts found for ID: " + id);
        }
        Shift shift = shiftOpt.get();

        List<LeaveResponse> leaveResponses = shift.getLeaves() != null ? shift.getLeaves().stream().map(leave -> new LeaveResponse(
                leave.getLeaveType(),
                leave.getStartTime(),
                leave.getEndTime(),
                leave.getPurpose()
        )).collect(Collectors.toList()) : new ArrayList<>();

        ShiftResponse shiftResponse = new ShiftResponse(
                shift.getShiftStartTime() != null ? shift.getShiftStartTime().format(formatter) : null,
                shift.getShiftEndTime() != null ? shift.getShiftEndTime().format(formatter) : null,
                shift.getStatus(),
                shift.getMonth(),
                shift.getShiftStartTime() != null ? shift.getShiftStartTime().getDayOfWeek().toString() : null,
                shift.getShiftEndTime() != null ? shift.getShiftEndTime().getDayOfWeek().toString() : null,
                shift.getShiftStartSelfie(),
                shift.getShiftEndSelfie(),
                shift.getLocation() != null ? shift.getLocation().getLatitude() : null,
                shift.getLocation() != null ? shift.getLocation().getLongitude() : null,
                leaveResponses
        );

        return List.of(shiftResponse);
    }

    public void deleteShiftById(Integer id) {
        if (!shiftRepository.existsById(id)) {
            throw new RuntimeException("No shift found for ID: " + id);
        }
        shiftRepository.deleteById(id);
    }
}