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

import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ShiftServiceImpl implements ShiftService {


    private final UploadImageHelper uploadImageHelper;
//    private final RetrieveImageHelper retrieveImageHelper;
    private final ShiftRepository shiftRepository;
    private static final DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

    public ShiftResponse startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        Shift shift = new Shift();
        shift.setShiftStartTime(shiftRequest.getShiftStart().withSecond(0).withNano(0));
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

        return createShiftResponse(savedShift, false, true, false); // True for shift start
    }

    public ShiftResponse endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        Shift shift = shiftRepository.findTopByStatusOrderByShiftStartTimeDesc(EfuelConstants.PRESENT);
        if (shift == null) {
            throw new Exception("No active shift found to update!");
        }

        shift.setShiftEndTime(shiftRequest.getShiftEnd().withSecond(0).withNano(0));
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

        return createShiftResponse(savedShift, false, false, true); // True for shift end
    }


//    public ShiftResponse requestLeave(ShiftRequestInput shiftRequest) throws Exception {
//        if (shiftRequest == null) {
//            throw new IllegalArgumentException("Shift request cannot be null.");
//        }
//        if (shiftRequest.getShiftId() == null) {
//            throw new IllegalArgumentException("The given id must not be null.");
//        }
//
//        String status = shiftRequest.getStatus();
//        System.out.println("Shift request status: " + status);
//        if (status == null || status.isEmpty()) {
//            throw new IllegalArgumentException("Status cannot be null or empty.");
//        }
//
//        if (EfuelConstants.LEAVE.equalsIgnoreCase(status) && shiftRequest.getLocation() != null) {
//            throw new IllegalArgumentException("Location should not be provided for leave requests.");
//        }
//
//        if (EfuelConstants.LEAVE.equalsIgnoreCase(status)) {
//            System.out.println("Processing leave request");
//
//            Optional<Shift> shiftOpt = shiftRepository.findById(shiftRequest.getShiftId());
//            if (shiftOpt.isEmpty()) {
//                throw new RuntimeException("Shift not found for ID: " + shiftRequest.getShiftId());
//            }
//            Shift shift = shiftOpt.get();
//
//            List<LeaveInput> leaveInputs = shiftRequest.getLeave();
//            for (LeaveInput leaveInput : leaveInputs) {
//                Leaves leave = new Leaves();
//                leave.setLeaveType(leaveInput.getLeaveType());
//                leave.setStartTime(leaveInput.getStartTime().withSecond(0).withNano(0));
//                leave.setEndTime(leaveInput.getEndTime().withSecond(0).withNano(0));
//                leave.setPurpose(leaveInput.getPurpose());
//                leave.setShift(shift);
//                shift.getLeaves().add(leave);
//            }
//
//            System.out.println("Saving shift with leaves: " + shift);
//
//            Shift savedShift = shiftRepository.save(shift);
//
//            System.out.println("Saved shift with leaves: " + savedShift);
//
//            return createShiftResponse(savedShift, true, false, false); // True for leave
//        } else {
//            throw new IllegalArgumentException("Invalid action type for leave request.");
//        }
//    }

    public ShiftResponse requestLeave(ShiftRequestInput shiftRequest) throws Exception {
        if (shiftRequest == null) {
            throw new IllegalArgumentException("Shift request cannot be null.");
        }

        String status = shiftRequest.getStatus();
        log.info("Shift request status: " + status);
        if (status == null || status.isEmpty()) {
            throw new IllegalArgumentException("Status cannot be null or empty.");
        }

        if (EfuelConstants.LEAVE.equalsIgnoreCase(status) && shiftRequest.getLocation() != null) {
            throw new IllegalArgumentException("Location should not be provided for leave requests.");
        }

        if (EfuelConstants.LEAVE.equalsIgnoreCase(status)) {
            log.info("Processing leave request");
            Shift shift = shiftRepository.findTopByStatusOrderByShiftStartTimeDesc(EfuelConstants.PRESENT);
            if (shift == null) {
                throw new RuntimeException("No active shift found to update!");
            }

            List<LeaveInput> leaveInputs = shiftRequest.getLeave();
            for (LeaveInput leaveInput : leaveInputs) {
                Leaves leave = new Leaves();
                leave.setLeaveType(leaveInput.getLeaveType());
                leave.setStartTime(leaveInput.getStartTime().withSecond(0).withNano(0));
                leave.setEndTime(leaveInput.getEndTime().withSecond(0).withNano(0));
                leave.setPurpose(leaveInput.getPurpose());
                leave.setShift(shift); // Assign shift automatically
                shift.getLeaves().add(leave);
            }

            log.info("Saving shift with leaves: " + shift);

            Shift savedShift = shiftRepository.save(shift);

            log.info("Saved shift with leaves: " + savedShift);

            return createShiftResponse(savedShift, true, false, false); // True for leave
        } else {
            throw new IllegalArgumentException("Invalid action type for leave request.");
        }
    }


    private ShiftResponse createShiftResponse(Shift shift, boolean isLeave, boolean isShiftStart, boolean isShiftEnd) {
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

        if (isShiftStart) {
            if (shift.getShiftStartTime() != null) {
                shiftStartTime = shift.getShiftStartTime().format(formatter);
                shiftStartDay = shift.getShiftStartTime().getDayOfWeek().toString();
                shiftStartSelfie = shift.getShiftStartSelfie();
            }
        } else if (isShiftEnd) {
            if (shift.getShiftEndTime() != null) {
                shiftEndTime = shift.getShiftEndTime().format(formatter);
                shiftEndDay = shift.getShiftEndTime().getDayOfWeek().toString();
                shiftEndSelfie = shift.getShiftEndSelfie();
            }
        }

        if (shift.getLocation() != null) {
            latitude = shift.getLocation().getLatitude();
            longitude = shift.getLocation().getLongitude();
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

    @Override
    public List<ShiftResponse> getShiftsByMonthAndStatus(String month, String status) {
        List<Shift> shifts;

        if (month != null && status != null) {
            shifts = shiftRepository.findShiftsByMonthAndStatus(month, status);
            log.info(" filter by month and status "+shifts.toString());
        } else if (month != null) {
            shifts = shiftRepository.findShiftsByMonth(month);
            log.info("filter by month"+shifts.toString());
        } else if (status != null) {
            shifts = shiftRepository.findShiftsByStatus(status);
            log.info("filter by sattus"+shifts.toString());
        } else {
            throw new RuntimeException("Month or status must be provided");
        }

        if (shifts.isEmpty()) {
            throw new RuntimeException("No shifts found for the given filters");
        }

        return shifts.stream()
                .map(shift -> createShiftResponse(shift, false, shift.getShiftStartTime() != null, shift.getShiftEndTime() != null))
                .collect(Collectors.toList());
    }

    @Override
    public void deleteByShiftId(Integer id) {
        Shift shift = shiftRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("No shift found for ID: " + id));
        shift.setActive(false);
        shiftRepository.save(shift);
    }

}