package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.model.Leaves;
import com.efuel.model.Location;
import com.efuel.model.Shift;
import com.efuel.model.User;
import com.efuel.repository.LeaveRepository;
import com.efuel.repository.ShiftRepository;
import com.efuel.repository.UserRepository;
import com.efuel.response.LeaveResponse;
import com.efuel.response.MultipleImageResponse;
import com.efuel.response.ShiftResponse;
import com.efuel.response.UserShiftDetailsResponse;
import com.efuel.service.ShiftService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Base64;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ShiftServiceImpl implements ShiftService {


    private final UploadImageHelper uploadImageHelper;
//    private final RetrieveImageHelper retrieveImageHelper;
    private final UserRepository userRepository;
    private final LeaveRepository leaveRepository;
    private final ShiftRepository shiftRepository;
    private static final DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");


    public ShiftResponse startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        Shift shift = new Shift();

        if (shiftRequest.getShiftStart() == null) {
            throw new IllegalArgumentException("Shift hasn't started yet!");
        }
        shift.setShiftStartTime(shiftRequest.getShiftStart().withSecond(0).withNano(0));
        shift.setStatus(shiftRequest.getStatus().toUpperCase());
        shift.setMonth(shiftRequest.getMonth());
        User user = userRepository.findById(shiftRequest.getUserId())
                .orElseThrow(() -> new RuntimeException("User not found"));
        shift.setUser(user);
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
        ShiftResponse response = createShiftResponse(savedShift, true, false);
        log.info("ShiftResponse for startShift: " + response);

        return response;
    }

    public ShiftResponse endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        List<Shift> shifts = shiftRepository.findTopByShiftEndTimeIsNullOrderByShiftStartTimeDesc();
        if (shifts.isEmpty()) {
            throw new Exception("No active shift found to update!");
        }

        Shift shift = shifts.get(0);
        log.info("Updating shift with ID: " + shift.getId());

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
        ShiftResponse response = createShiftResponse(savedShift, false, true);
        log.info("ShiftResponse for endShift: " + response);

        return response;
    }

    private ShiftResponse createShiftResponse(Shift shift, boolean isShiftStart, boolean isShiftEnd) {
        String shiftStartTime = null;
        String shiftEndTime = null;
        String shiftStartDay = null;
        String shiftEndDay = null;
        String shiftStartSelfie = null;
        String shiftEndSelfie = null;
        String latitude = null;
        String longitude = null;

        if (shift.getShiftStartTime() != null) {
            shiftStartTime = shift.getShiftStartTime().format(formatter);
            shiftStartDay = shift.getShiftStartTime().getDayOfWeek().toString();
            shiftStartSelfie = shift.getShiftStartSelfie();
        }

        if (shift.getShiftEndTime() != null) {
            shiftEndTime = shift.getShiftEndTime().format(formatter);
            shiftEndDay = shift.getShiftEndTime().getDayOfWeek().toString();
            shiftEndSelfie = shift.getShiftEndSelfie();
        }

        if (shift.getLocation() != null) {
            latitude = shift.getLocation().getLatitude();
            longitude = shift.getLocation().getLongitude();
        }

        return ShiftResponse.builder()
                .shiftId(shift.getId())
                .shiftStartTime(shiftStartTime)
                .shiftEndTime(shiftEndTime)
                .status(shift.getStatus())
                .month(shift.getMonth())
                .shiftStartDay(shiftStartDay)
                .shiftEndDay(shiftEndDay)
                .shiftStartSelfie(shiftStartSelfie)
                .shiftEndSelfie(shiftEndSelfie)
                .latitude(latitude)
                .longitude(longitude)
                .build();
    }
    public void requestLeave(LeaveInput leaveInput) throws Exception {
            if (leaveInput == null) {
                throw new IllegalArgumentException("Leave request cannot be null.");
            }

            if (!EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType()) &&
                    !EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
                throw new IllegalArgumentException("Invalid leave type. Use 'HALF_DAY' or 'FULL_DAY'.");
            }

            User user = userRepository.findById(leaveInput.getUserId())
                    .orElseThrow(() -> new RuntimeException("User not found"));

            String month = formatMonth(leaveInput.getStartTime());
            Leaves leave = new Leaves();
            leave.setLeaveType(leaveInput.getLeaveType());
            leave.setStartTime(leaveInput.getStartTime().withSecond(0).withNano(0));
            leave.setEndTime(leaveInput.getEndTime().withSecond(0).withNano(0));
            leave.setPurpose(leaveInput.getPurpose());
            leave.setStatus(EfuelConstants.PENDING);
            leave.setMonth(month);
            leave.setUser(user);
            leaveRepository.save(leave);
            log.info("Month: " + month);
        }

        private String formatMonth(LocalDateTime dateTime) {
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy");
            return dateTime.format(formatter).toUpperCase(); // Convert to uppercase for the desired format
        }


    @Override
    public void deleteByUserId(Integer id) {
        userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found for ID: " + id));
        List<Leaves> leaves = leaveRepository.findByUserId(id);
        if (leaves != null && !leaves.isEmpty()) {
            leaveRepository.deleteAll(leaves);
            log.info("Leave records deleted for user ID: " + id);
        } else {
            throw new RuntimeException("No leave records found for user ID: " + id);
        }

    }

    public UserShiftDetailsResponse getUserShiftDetails(Integer userId, String status, String month) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("User not found for ID: " + userId));

        List<Shift> shifts;
        if (status != null && month != null) {
            shifts = shiftRepository.findByStatusAndMonth(userId, status, month);
        } else if (status != null) {
            shifts = shiftRepository.findByStatus(userId, status);
        } else if (month != null) {
            shifts = shiftRepository.findByMonth(userId, month);
        } else {
            shifts = shiftRepository.findByUserId(userId);
        }

        List<ShiftResponse> shiftResponses = shifts.stream()
                .map(shift -> createShiftResponse(shift, shift.getShiftStartTime() != null, shift.getShiftEndTime() != null))
                .collect(Collectors.toList());

        log.info("Fetching leaves for user ID: {} and month: {}", userId, month);
        List<Leaves> leaves = leaveRepository.findByUserIdAndMonth(userId, month);
        log.info("Fetched leaves: {}", leaves);

        List<LeaveResponse> leaveResponses = leaves.stream()
                .map(leave -> new LeaveResponse(leave.getLeaveType(), leave.getStartTime(), leave.getEndTime(), leave.getPurpose()))
                .collect(Collectors.toList());

        return new UserShiftDetailsResponse(userId, shiftResponses, leaveResponses);
    }
}