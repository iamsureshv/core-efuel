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
import java.util.Base64;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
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
        shift.setShiftEndTime(null);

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
        Shift shift = (Shift) shiftRepository.findTopByUserIdAndShiftEndTimeIsNullOrderByShiftStartTimeDesc(shiftRequest.getUserId())
                .orElseThrow(() -> new Exception("No active shift found to update!"));

        log.info("Shift Start Time (from request): {}", shiftRequest.getShiftStart());
        log.info("Ongoing Shift Start Time (from database): {}", shift.getShiftStartTime());

        if (!shift.getShiftStartTime().toLocalDate().equals(shiftRequest.getShiftStart().toLocalDate())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Shift start date mismatch! Shift update not allowed.");
        }

        if (shiftRequest.getShiftEnd() != null && shiftRequest.getShiftEnd().isBefore(shiftRequest.getShiftStart())) {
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

        // Update attendance details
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
    public void requestLeave(LeaveInput leaveInput) {
        if (leaveInput == null) {
            throw new IllegalArgumentException("Leave request cannot be null.");
        }

        if (!EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType()) &&
                !EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
            throw new IllegalArgumentException("Invalid leave type. Use 'HALF_DAY' or 'FULL_DAY'.");
        }

        User user = userRepository.findById(leaveInput.getUserId())
                .orElseThrow(() -> new RuntimeException("User not found"));

        LocalDate leaveDate = leaveInput.getStartTime().toLocalDate();
        Optional<Shift> existingShift = shiftRepository.findByUserIdAndShiftStartDate(
                leaveInput.getUserId(), leaveDate
        );

        if (existingShift.isPresent()) {
            Shift shift = existingShift.get();
            LocalDateTime shiftStart = shift.getShiftStartTime();
            LocalDateTime shiftEnd = shift.getShiftEndTime();

            if (EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
                throw new RuntimeException("User is scheduled for a shift on this day and cannot take a full-day leave.");
            }

            if (leaveInput.getStartTime().isBefore(shiftEnd) && leaveInput.getEndTime().isAfter(shiftStart)) {
                throw new RuntimeException("User is scheduled for a shift at this time. Half-day leave cannot fully overlap.");
            }
        }

        Leaves leave = new Leaves();
        leave.setLeaveType(leaveInput.getLeaveType());
        leave.setStartTime(leaveInput.getStartTime().withSecond(0).withNano(0));
        leave.setEndTime(leaveInput.getEndTime().withSecond(0).withNano(0));
        leave.setPurpose(leaveInput.getPurpose());
        leave.setStatus(EfuelConstants.PENDING);
        leave.setUser(user);
        leaveRepository.save(leave);
        
        AttendanceDetails attendance = new AttendanceDetails();
        attendance.setUser(user);
        attendance.setStartDate(leave.getStartTime());
        attendance.setStatus(EfuelConstants.PENDING);
        attendance.setEndDate(leave.getEndTime());
        attendanceDetailsRepository.save(attendance);

        log.info("Leave & Attendance Saved: " + leave.getStatus());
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
    public List<AttendanceDetailsResponse> getAttendanceDetails(Integer userId, String status, String month) {
        YearMonth yearMonth = month != null ? YearMonth.parse(month, DateTimeFormatter.ofPattern("MMMM-yyyy", Locale.ENGLISH)) : null;

        List<AttendanceDetails> attendanceDetailsList;

        if (status != null && yearMonth != null) {
            LocalDateTime startDate = yearMonth.atDay(1).atStartOfDay();
            LocalDateTime endDate = yearMonth.atEndOfMonth().atTime(23, 59, 59);
            attendanceDetailsList = attendanceDetailsRepository.findByUserIdAndStatusAndStartDateBetween(userId, status, startDate, endDate);
        } else if (yearMonth != null) {
            LocalDateTime startDate = yearMonth.atDay(1).atStartOfDay();
            LocalDateTime endDate = yearMonth.atEndOfMonth().atTime(23, 59, 59);
            attendanceDetailsList = attendanceDetailsRepository.findByUserIdAndStartDateBetween(userId, startDate, endDate);
        } else if (status != null) {
            attendanceDetailsList = attendanceDetailsRepository.findByUserIdAndStatus(userId, status);
        } else {
            attendanceDetailsList = attendanceDetailsRepository.findByUserId(userId);
        }
        return attendanceDetailsList.stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }

    private AttendanceDetailsResponse mapToResponse(AttendanceDetails attendance) {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

        return AttendanceDetailsResponse.builder()
                .id(attendance.getId()) // Include ID
                .status(attendance.getStatus()) // Include Status
                .startDate(attendance.getStartDate().format(formatter)) // Format Start Date
                .endDate(attendance.getEndDate() != null ? attendance.getEndDate().format(formatter) : null) // Format End Date
                .build();
    }

    public List<ShiftResponse> getShiftDetailsByDate(Integer userId, String startDate, String endDate) {
        try {
            log.info("Parsing start date: " + startDate + ", end date: " + endDate);
            DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

            LocalDateTime startLocalDateTime = LocalDateTime.parse(startDate, inputFormatter);
            LocalDateTime endLocalDateTime = LocalDateTime.parse(endDate, inputFormatter);
            List<Shift> shifts = shiftRepository.findShiftsByUserAndDateRange(userId, startLocalDateTime, endLocalDateTime);

            log.info("Total Shifts Retrieved: " + shifts.size());
            List<ShiftResponse> presentShifts = shifts.stream()
                    .filter(shift -> "PRESENT".equalsIgnoreCase(shift.getStatus()))
                    .map(this::createShiftResponse)
                    .collect(Collectors.toList());
                log.info("Filtered Present Shifts: " + presentShifts.size());

            return presentShifts;
        } catch (DateTimeParseException e) {
            log.info("Error parsing date: " + e.getMessage());
            throw new RuntimeException("Invalid date format. Please use 'dd-MM-yyyy HH:mm'.");
        }
    }

    @Override
    public List<LeaveResponse> getLeaves(Integer userId, LocalDateTime startDate, LocalDateTime endDate, String status) {
        List<Leaves> leaves = leaveRepository.findLeavesByFilters(userId, startDate, endDate, status);

        return leaves.stream().map(leave -> {
            LeaveResponse.LeaveResponseBuilder builder = LeaveResponse.builder()
                    .leaveId(leave.getId())
                    .type(leave.getLeaveType())
                    .startTime(leave.getStartTime())
                    .endTime(leave.getEndTime())
                    .purpose(leave.getPurpose())
                    .status(leave.getStatus());

            if (EfuelConstants.REJECTED.equals(leave.getStatus())) {
                builder.remarks(leave.getRemarks());
            }

            return builder.build();
        }).collect(Collectors.toList());
    }


    @Override
    public void approveLeave(Integer leaveId, Integer adminId, boolean approve, String remarks) {
        Leaves leave = leaveRepository.findById(leaveId)
                .orElseThrow(() -> new RuntimeException("Leave not found"));
        User admin = userRepository.findById(adminId)
                .orElseThrow(() -> new RuntimeException("Admin not found"));

        if (admin.getRole().getRoleName() != Roles.ADMIN) {
            throw new RuntimeException("User is not authorized to approve leaves.");
        }

        if (approve) {
            leave.setStatus(EfuelConstants.APPROVED);
            leave.setRemarks(null);
        } else {
            leave.setStatus(EfuelConstants.REJECTED);
            leave.setRemarks(remarks);
        }

        leaveRepository.save(leave);

        AttendanceDetails attendance = attendanceDetailsRepository.findByUserIdAndEndDate(
                leave.getUser().getId(), leave.getEndTime());

        if (attendance != null) {
            attendance.setStatus(approve ? EfuelConstants.APPROVED : EfuelConstants.REJECTED);
            attendanceDetailsRepository.save(attendance);
        }

        log.info("Leave Status Updated: " + leave.getStatus());
    }


    public void updateByLeaveId(Integer leaveId, LeaveInput leaveInput) {
        Leaves leave = leaveRepository.findById(leaveId)
                .orElseThrow(() -> new RuntimeException("Leave record not found"));
        if (!"pending".equalsIgnoreCase(leave.getStatus())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Leave record cannot be updated as it is not in pending status.");
        }
        updateLeaveFieldsWithoutUserId(leave, leaveInput);
        leaveRepository.save(leave);
    }

    @Override
    public List<PendingLeaveResponse> getPendingLeaveRequests() {
        List<Leaves> pendingLeaves = leaveRepository.findByStatus("Pending");
        return pendingLeaves.stream()
                .map(leave -> PendingLeaveResponse.builder()
                        .leaveId(leave.getId())
                        .type(leave.getLeaveType())
                        .startTime(leave.getStartTime())
                        .endTime(leave.getEndTime())
                        .purpose(leave.getPurpose())
                        .status(leave.getStatus())
                        .employeeName(leave.getUser().getFullName())
                        .role(leave.getUser().getRole().getRoleName().name())
                        .build())
                .collect(Collectors.toList());
    }
    private void updateLeaveFieldsWithoutUserId(Leaves leave, LeaveInput leaveInput) {
        leave.setLeaveType(leaveInput.getLeaveType());
        leave.setStartTime(leaveInput.getStartTime());
        leave.setEndTime(leaveInput.getEndTime());
        leave.setPurpose(leaveInput.getPurpose());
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

}