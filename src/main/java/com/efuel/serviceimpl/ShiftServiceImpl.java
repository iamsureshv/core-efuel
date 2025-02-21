package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.model.*;
import com.efuel.repository.AttendanceDetailsRepository;
import com.efuel.repository.LeaveRepository;
import com.efuel.repository.ShiftRepository;
import com.efuel.repository.UserRepository;
import com.efuel.response.*;
import com.efuel.service.ShiftService;
import jakarta.persistence.Table;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class ShiftServiceImpl implements ShiftService {


    private final UploadImageHelper uploadImageHelper;
    private final UserRepository userRepository;
    private final LeaveRepository leaveRepository;
    private final ShiftRepository shiftRepository;
    private final AttendanceDetailsRepository attendanceDetailsRepository;
    private static final DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

    public ShiftResponse startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        Shift shift = new Shift();

        if (shiftRequest.getShiftStart() == null) {
            throw new IllegalArgumentException("Shift hasn't started yet!");
        }
        shift.setShiftStartTime(shiftRequest.getShiftStart().withSecond(0).withNano(0));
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
                String filePath = response.getFileNames().get(0);
                shift.setShiftStartSelfie(filePath);

                byte[] imageBytes = shiftSelfie.getBytes();
                String encodedImage = Base64.getEncoder().encodeToString(imageBytes);
                saveEncodedImageToFile(encodedImage, filePath);
            }
        }

        shift.setStatus("Ongoing");
        Shift savedShift = shiftRepository.save(shift);
        ShiftResponse response = createShiftResponse(savedShift, true, false);
        log.info("ShiftResponse for startShift: " + response);

        AttendanceDetails attendance = new AttendanceDetails();
        attendance.setStatus("Ongoing");
        attendance.setStartDate(shift.getShiftStartTime());
        attendance.setEndDate(null);
        attendance.setUser(user);
        attendanceDetailsRepository.save(attendance);

        return response;
    }

    public ShiftResponse endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        List<Shift> shifts = shiftRepository.findTopByShiftEndTimeIsNullOrderByShiftStartTimeDesc();
        log.info("Retrieved shifts: {}", shifts);

        if (shifts.isEmpty()) {
            throw new Exception("No active shift found to update!");
        }

        Shift shift = shifts.get(0);
        if (!shift.getShiftStartTime().toLocalDate().equals(shiftRequest.getShiftStart().toLocalDate())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Shift start date mismatch! Shift update not allowed.");
        }

        if (shiftRequest.getShiftEnd() != null && shiftRequest.getShiftEnd().isBefore(shift.getShiftStartTime())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Shift end time cannot be before shift start time.");
        }
        log.info("Updating shift with ID: {} (Shift Start Time: {})", shift.getId(), shift.getShiftStartTime());

        shift.setShiftEndTime(shiftRequest.getShiftEnd() != null ? shiftRequest.getShiftEnd().withSecond(0).withNano(0) : null);

        if (shiftRequest.getLocation() != null) {
            Location location = new Location();
            location.setLatitude(shiftRequest.getLocation().getLatitude());
            location.setLongitude(shiftRequest.getLocation().getLongitude());
            shift.setLocation(location);
        }

        if (shiftSelfie != null && !shiftSelfie.isEmpty()) {
            MultipleImageResponse response = uploadImageHelper.uploadImages(List.of(shiftSelfie));
            if (EfuelConstants.SUCCESS.equals(response.getStatus()) && !response.getFileNames().isEmpty()) {
                String filePath = response.getFileNames().get(0);
                shift.setShiftEndSelfie(filePath);

                byte[] imageBytes = shiftSelfie.getBytes();
                String encodedImage = Base64.getEncoder().encodeToString(imageBytes);
                saveEncodedImageToFile(encodedImage, filePath);
            }
        }
        shift.setStatus("Present");
        Shift savedShift = shiftRepository.save(shift);
        ShiftResponse response = createShiftResponse(savedShift, false, true);
        log.info("ShiftResponse for endShift: " + response);
        AttendanceDetails attendance = attendanceDetailsRepository.findByUserAndStartDate(shift.getUser(), shift.getShiftStartTime())
                .orElseThrow(() -> new RuntimeException("Attendance record not found"));
        attendance.setEndDate(shift.getShiftEndTime());
        attendance.setStatus("Present");
        attendanceDetailsRepository.save(attendance);
        return response;
    }

    private void saveEncodedImageToFile(String encodedImage, String filePath) throws IOException {
        Path path = Paths.get(filePath);
        log.info("Saving encoded image to file path: {}", path);
        Files.write(path, encodedImage.getBytes());
    }

    private String getEncodedImageFromFile(String filePath) {
        Path path = Paths.get(filePath);
        log.info("Attempting to read file from path: {}", path);
        if (!Files.exists(path)) {
            log.error("File does not exist at path: " + filePath);
            return null;
        }
        try {
            return new String(Files.readAllBytes(path));
        } catch (IOException e) {
            log.error("Failed to read encoded image from file path: " + filePath, e);
            return null;
        }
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
            shiftStartSelfie = getEncodedImageFromFile(shift.getShiftStartSelfie());
        }

        if (shift.getShiftEndTime() != null) {
            shiftEndTime = shift.getShiftEndTime().format(formatter);
            shiftEndDay = shift.getShiftEndTime().getDayOfWeek().toString();
            shiftEndSelfie = getEncodedImageFromFile(shift.getShiftEndSelfie());
        }

        if (shift.getLocation() != null) {
            latitude = shift.getLocation().getLatitude();
            longitude = shift.getLocation().getLongitude();
        }

        return ShiftResponse.builder()
                .shiftId(shift.getId())
                .shiftStartTime(shiftStartTime)
                .shiftEndTime(shiftEndTime)
                .month(shift.getMonth())
                .shiftStartDay(shiftStartDay)
                .shiftEndDay(shiftEndDay)
                .shiftStartSelfie(shiftStartSelfie)
                .shiftEndSelfie(shiftEndSelfie)
                .latitude(latitude)
                .longitude(longitude)
                .build();
    }


    @Transactional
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
        Optional<Leaves> existingLeave = leaveRepository.findByUserIdAndStartTime(
                leaveInput.getUserId(), leaveInput.getStartTime()
        );

        if (existingLeave.isPresent()) {
            throw new RuntimeException("Leave already exists for this user on the given date.");
        }
        Leaves leave = new Leaves();
        leave.setLeaveType(leaveInput.getLeaveType());
        leave.setStartTime(leaveInput.getStartTime().withSecond(0).withNano(0));
        leave.setEndTime(leaveInput.getEndTime().withSecond(0).withNano(0));
        leave.setPurpose(leaveInput.getPurpose());
        leave.setStatus(EfuelConstants.PENDING);
//        leave.setStatus(EfuelConstants.LEAVE);
        leave.setUser(user);
        leaveRepository.save(leave);

        System.out.println("Leave Saved: " + leave.getStatus());
        AttendanceDetails attendance = new AttendanceDetails();
        attendance.setStatus(EfuelConstants.PENDING);
//        attendance.setStatus(EfuelConstants.LEAVE);
        attendance.setStartDate(leave.getStartTime());
        attendance.setEndDate(leave.getEndTime());
        attendance.setUser(user);
        attendanceDetailsRepository.save(attendance);

        System.out.println("Attendance Saved: " + attendance.getStatus());
    }
    @Override
    public void deleteByLeaveId(Integer leaveId) {
        Leaves leave = leaveRepository.findById(leaveId)
                .orElseThrow(() -> new RuntimeException("Leave record not found for ID: " + leaveId));
        if ("APPROVED".equalsIgnoreCase(leave.getStatus())) {
            throw new RuntimeException("Cannot delete leave record with ID: " + leaveId + " as it is already approved.");
        }

        leaveRepository.delete(leave);
        log.info("Leave record deleted for leave ID: " + leaveId);
    }

    @Override
    public void deleteByUserId(Integer userId) {
        List<Leaves> leaves = leaveRepository.findByUserId(userId);
        if (leaves.isEmpty()) {
            throw new RuntimeException("No leave records found for user ID: " + userId);
        }

        for (Leaves leave : leaves) {
            if ("APPROVED".equalsIgnoreCase(leave.getStatus())) {
                throw new RuntimeException("Cannot delete leave record with ID: " + leave.getId() + " as it is already approved.");
            }
            leaveRepository.delete(leave);
            log.info("Leave record deleted for leave ID: " + leave.getId());
        }
    }
    @Override
    public List<AttendanceDetails> getAttendanceDetails(Integer userId, String status, String month) {
        YearMonth yearMonth = month != null ? YearMonth.parse(month, DateTimeFormatter.ofPattern("MMMM-yyyy", Locale.ENGLISH)) : null;

        if (status != null && yearMonth != null) {
            LocalDateTime startDate = yearMonth.atDay(1).atStartOfDay();
            LocalDateTime endDate = yearMonth.atEndOfMonth().atTime(23, 59, 59);
            return attendanceDetailsRepository.findByUserIdAndStatusAndStartDateBetween(userId, status, startDate, endDate);
        } else if (yearMonth != null) {
            LocalDateTime startDate = yearMonth.atDay(1).atStartOfDay();
            LocalDateTime endDate = yearMonth.atEndOfMonth().atTime(23, 59, 59);
            return attendanceDetailsRepository.findByUserIdAndStartDateBetween(userId, startDate, endDate);
        } else if (status != null) {
            return attendanceDetailsRepository.findByUserIdAndStatus(userId, status);
        } else {
            return attendanceDetailsRepository.findByUserId(userId);
        }
    }
    public List<ShiftResponse> getShiftDetailsByDate(Integer userId, String startDate, String endDate) {
        try {
            System.out.println("Parsing start date: " + startDate + ", end date: " + endDate);
            DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

            LocalDateTime startLocalDateTime = LocalDateTime.parse(startDate, inputFormatter);
            LocalDateTime endLocalDateTime = LocalDateTime.parse(endDate, inputFormatter);
            List<Shift> shifts = shiftRepository.findShiftsByUserAndDateRange(userId, startLocalDateTime, endLocalDateTime);

            System.out.println("Total Shifts Retrieved: " + shifts.size());
            List<ShiftResponse> presentShifts = shifts.stream()
                    .filter(shift -> "PRESENT".equalsIgnoreCase(shift.getStatus()))
                    .map(this::createShiftResponse)
                    .collect(Collectors.toList());

            System.out.println("Filtered Present Shifts: " + presentShifts.size());

            return presentShifts;
        } catch (DateTimeParseException e) {
            System.out.println("Error parsing date: " + e.getMessage());
            throw new RuntimeException("Invalid date format. Please use 'dd-MM-yyyy HH:mm'.");
        }
    }

    @Override
    public List<LeaveResponse> getLeaves(Integer userId, LocalDateTime startDate, LocalDateTime endDate, String status) {
        List<Leaves> leaves = leaveRepository.findLeavesByFilters(userId, startDate, endDate, status);

        return leaves.stream().map(leave -> LeaveResponse.builder()
                .leaveId(leave.getId())
                .type(leave.getLeaveType())
                .startTime(leave.getStartTime())
                .endTime(leave.getEndTime())
                .purpose(leave.getPurpose())
                .status(leave.getStatus())
                .build()
        ).collect(Collectors.toList());
    }

    private ShiftResponse createShiftResponse(Shift shift) {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

        String shiftStartTime = shift.getShiftStartTime() != null ? shift.getShiftStartTime().format(formatter) : null;
        String shiftEndTime = shift.getShiftEndTime() != null ? shift.getShiftEndTime().format(formatter) : null;
        String shiftStartDay = shift.getShiftStartTime() != null ? shift.getShiftStartTime().getDayOfWeek().toString() : null;
        String shiftEndDay = shift.getShiftEndTime() != null ? shift.getShiftEndTime().getDayOfWeek().toString() : null;
        String shiftStartSelfie = shift.getShiftStartSelfie() != null ? getEncodedImageFromFile(shift.getShiftStartSelfie()) : null;
        String shiftEndSelfie = shift.getShiftEndSelfie() != null ? getEncodedImageFromFile(shift.getShiftEndSelfie()) : null;
        String latitude = shift.getLocation() != null ? shift.getLocation().getLatitude() : null;
        String longitude = shift.getLocation() != null ? shift.getLocation().getLongitude() : null;

        return ShiftResponse.builder()
                .shiftId(shift.getId())
                .shiftStartTime(shiftStartTime)
                .shiftEndTime(shiftEndTime)
                .month(shift.getMonth())
                .shiftStartDay(shiftStartDay)
                .shiftEndDay(shiftEndDay)
                .shiftStartSelfie(shiftStartSelfie)
                .shiftEndSelfie(shiftEndSelfie)
                .latitude(latitude)
                .longitude(longitude)
                .build();
    }

    public List<AttendanceDetailsResponse> getLeaveAttendanceDetailsByDate(Integer userId, String date) {
        try {
            log.info("Parsing date: " + date);
            LocalDate localDate = LocalDate.parse(date, DateTimeFormatter.ofPattern("dd-MM-yyyy"));
            LocalDateTime startOfDay = localDate.atStartOfDay();
            LocalDateTime endOfDay = localDate.atTime(23, 59, 59);

            List<AttendanceDetails> attendanceDetailsList = attendanceDetailsRepository.findByUserIdAndDate(userId, startOfDay, endOfDay);

            log.info("Filtered Attendance Details: " + attendanceDetailsList.size());

            List<Leaves> leaves = attendanceDetailsList.stream()
                    .flatMap(attendanceDetails -> userRepository.findById(attendanceDetails.getUser().getId()).get().getLeaves().stream()
                            .filter(leave -> "Leave".equals(leave.getStatus())
                                    && !leave.getStartTime().toLocalDate().isAfter(localDate)
                                    && !leave.getEndTime().toLocalDate().isBefore(localDate)))
                    .collect(Collectors.toList());

            log.info("Filtered Leaves: " + leaves.size());

            List<AttendanceDetailsResponse> responseList = new ArrayList<>();
            for (Leaves leave : leaves) {
                log.info("Processing Leave: " + leave);

                List<LeaveResponse> leaveResponses = new ArrayList<>();
                leaveResponses.add(createLeaveResponse(leave));

                responseList.add(AttendanceDetailsResponse.builder()
                        .date(leave.getStartTime().toLocalDate().toString())
                        .status(leave.getStatus())
                        .shifts(null)
                        .leaves(leaveResponses)
                        .build());
            }

            return responseList;
        } catch (DateTimeParseException e) {
            log.info("Error parsing date: " + e.getMessage());
            throw new RuntimeException("Invalid date format. Please use 'dd-MM-yyyy'.");
        }
    }


    private LeaveResponse createLeaveResponse(Leaves leave) {
        return LeaveResponse.builder()
                .leaveId(leave.getId())
                .type(leave.getLeaveType())
                .startTime(leave.getStartTime())
                .endTime(leave.getEndTime())
                .purpose(leave.getPurpose())
                .status(leave.getStatus())
                .build();
    }
}