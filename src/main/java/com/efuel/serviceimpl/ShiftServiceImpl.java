package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.ShiftService;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.SimpleDateFormat;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
@RequiredArgsConstructor
@Slf4j
public class ShiftServiceImpl implements ShiftService {


    private final UploadImageHelper uploadImageHelper;
    private final UserRepository userRepository;
    private final LeaveRepository leaveRepository;
    private final ShiftRepository shiftRepository;
    private final AttendanceDetailsRepository attendanceDetailsRepository;
    private final DropDownRepository dropDownRepository;
    private final FuelApprovalRepository fuelApprovalRepository;
    private final NotificationDetailsRepository notificationDetailsRepository;
    private final UserNoticeMappingRepository userNoticeMappingRepository;
    private final AdvanceSalaryRepository advanceSalaryRepository;
    private final PetrolPumpDropDownRepository petrolPumpDropDownRepository;

    private static final DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

    public String startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        if ("START".equalsIgnoreCase(shiftRequest.getAction()) && shiftRequest.getShiftEnd() != null) {
            throw new IllegalArgumentException("Shift end time should be null when starting a shift.");
        }
        if (shiftRequest.getShiftStart() == null) {
            throw new IllegalArgumentException("Shift hasn't started yet!");
        }
        if (shiftRequest.getShiftStart().equals(shiftRequest.getShiftEnd())) {
            throw new IllegalArgumentException("Shift start time should not be the same as shift end time.");
        }
        String expectedMonth = shiftRequest.getShiftStart().getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
        if (!expectedMonth.equalsIgnoreCase(shiftRequest.getMonth().split("-")[0])) {
            throw new IllegalArgumentException("Enter correct month. The month should be: " + expectedMonth);
        }
        User user = userRepository.findById(shiftRequest.getUserId())
                .orElseThrow(() -> new RuntimeException("User not found"));
        // Check if employee is on leave during this shift start
        boolean onLeave = leaveRepository.existsActiveLeaveDuringShift(
                user,
                shiftRequest.getShiftStart()
        );

        if (onLeave) {
            throw new RuntimeException("Employee is on leave during this time. Shift cannot be started.");
        }

        Shift shift = new Shift();
        shift.setShiftStartTime(shiftRequest.getShiftStart().withSecond(0).withNano(0));
        shift.setShiftEndTime(null);
        shift.setMonth(shiftRequest.getMonth());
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
        shift.setPetrolPumpId(shiftRequest.getPetrolPumpId());
        shift.setShiftDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10));
        Shift savedShift = shiftRepository.save(shift);
        ShiftResponse response = createShiftResponse(savedShift, true, false);
        log.info("ShiftResponse for startShift: " + response);

        AttendanceDetails attendance = new AttendanceDetails();
        attendance.setStatus("Ongoing");
        attendance.setStartDate(shift.getShiftStartTime());
        attendance.setDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10));
        attendance.setEndDate(null);
        attendance.setUser(user);
        attendanceDetailsRepository.save(attendance);
        saveAndNotifyShiftEvent(user,shiftRequest.getPetrolPumpId(), "Started", shift);
        return "Shift started successfully.";
    }


    public boolean isValidDate(String dateStr, String pattern) {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern(pattern);
        try {
            LocalDate.parse(dateStr, formatter);
            return true;
        } catch (DateTimeParseException e) {
            return false;
        }
    }

    public String endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception {
        if (shiftRequest.getShiftStart() == null || shiftRequest.getShiftEnd() == null) {
            throw new IllegalArgumentException("Shift start and end times must not be null.");
        }
        if (shiftRequest.getShiftStart().equals(shiftRequest.getShiftEnd())) {
            throw new IllegalArgumentException("Shift start time should not be the same as shift end time.");
        }
        if (!isValidDate(shiftRequest.getShiftStart().toLocalDate().toString(), "yyyy-MM-dd")) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid shift start date. Please provide a valid date.");
        }
        String startMonth = shiftRequest.getShiftStart().getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
        String endMonth = shiftRequest.getShiftEnd().getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
        String[] monthParts = shiftRequest.getMonth().split("-");
        if (monthParts.length != 2) {
            throw new IllegalArgumentException("Enter correct month format: Month-Year");
        }
        String providedMonth = capitalizeFirstLetter(monthParts[0].toLowerCase());

        if (!startMonth.equals(providedMonth) && !endMonth.equals(providedMonth)) {
            throw new IllegalArgumentException("Enter correct month. The month should be either: " + startMonth + " or " + endMonth);
        }

        Shift shift = (Shift) shiftRepository.findTopByUserIdAndShiftEndTimeIsNullOrderByShiftStartTimeDesc(shiftRequest.getUserId())
                .orElseThrow(() -> new Exception("No active shift found to update!"));

        log.info("Shift Start Time (from request): {}", shiftRequest.getShiftStart(),"Ongoing Shift Start Time (from database): {}", shift.getShiftStartTime());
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
        saveAndNotifyShiftEvent(shift.getUser(), shiftRequest.getPetrolPumpId(), "Ended", shift);
        return "Shift ended successfully.";
    }

    private String capitalizeFirstLetter(String str) {
        if (str == null || str.isEmpty()) {
            return str;
        }
        return str.substring(0, 1).toUpperCase() + str.substring(1);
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


    public void saveAndNotifyShiftEvent(User attendant, Integer petrolPumpId, String eventType, Shift shift) {
        String roleName = getRoleName(attendant);

        NotificationDetails notification = new NotificationDetails();
        notification.setTitle(roleName + " Shift " + eventType);
        notification.setSubject(roleName + " " + attendant.getFullName() + " has " + eventType.toLowerCase() + " their shift.");
        notification.setNotificationType("SHIFT " + eventType.toUpperCase());
        notification.setStatus("Pending");
        notification.setPetrolPumpId(petrolPumpId);

        NotificationDetails savedNotification = notificationDetailsRepository.save(notification);

        List<User> petrolPumpAdmins = userRepository.findAdminsByPetrolPumpId(petrolPumpId);
        if (CollectionUtils.isEmpty(petrolPumpAdmins)) {
            log.warn("No petrol pump admin found for petrol pump ID: {}", petrolPumpId);
            return;
        }

        List<UserNoticeMapping> mappings = new ArrayList<>();
        for (User admin : petrolPumpAdmins) {
            UserNoticeMapping mapping = new UserNoticeMapping();
            mapping.setReceiverId(admin.getId());
            mapping.setSenderId(attendant.getId());
            mapping.setNotificationId(savedNotification.getId());
            mapping.setIsRead(false);
            mappings.add(mapping);
        }
        userNoticeMappingRepository.saveAll(mappings);

        List<String> adminDeviceTokens = petrolPumpAdmins.stream()
                .map(User::getDeviceId)
                .filter(token -> token != null && !token.isBlank())
                .toList();

        if (!adminDeviceTokens.isEmpty()) {
            NotificationRequestNew request = new NotificationRequestNew();
            request.setTitle(notification.getTitle());
            request.setBody(notification.getSubject());
            request.setDeviceTokens(adminDeviceTokens);
           // request.setData(Map.of(EfuelConstants.ACTION,eventType.toUpperCase()));
            request.setData(Map.of(
                    "attendantName", attendant.getFullName(),
                    "action","SHIFT " + eventType.toUpperCase(),
                    "roleName", roleName,
                    "eventType", eventType,
                    "notificationId", String.valueOf(savedNotification.getId())
            ));
            String result = PushNotificationService.sendNotificationToMultipleDevices(request);
            log.info("Push Notification Result: {}", result);
        }
    }

    @NotNull
    private static String getRoleName(User attendant) {
        String roleName = null;
        if (attendant.getRole() != null) {
            String roleEnum = attendant.getRole().getRoleName().name(); // Assuming RoleName is an Enum
            switch (roleEnum) {
                case "CUSTOMER_ATTENDANT" -> roleName = "Customer Attendant";
                case "MANAGER" -> roleName = "Manager";
                default -> roleName = roleEnum.substring(0, 1).toUpperCase() + roleEnum.substring(1).toLowerCase();
            }
        } else {
            roleName =" User";
        }
        return roleName;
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

//    @Transactional
//    public void requestLeave(LeaveInput leaveInput) {
//        if (leaveInput == null) {
//            throw new IllegalArgumentException("Leave request cannot be null.");
//        }
//
//        if (!EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType()) &&
//                !EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
//            throw new IllegalArgumentException("Invalid leave type. Use 'HALF_DAY' or 'FULL_DAY'.");
//        }
//
//        if (EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType())) {
//            if (leaveInput.getEndTime() != null && !leaveInput.getStartTime().isEqual(leaveInput.getEndTime())) {
//                throw new IllegalArgumentException("For HALF_DAY leave, start time and end time must be the same.");
//            }
//            leaveInput.setEndTime(leaveInput.getStartTime());
//        }
//
//        if (EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
//            if (leaveInput.getStartTime() == null || leaveInput.getEndTime() == null) {
//                throw new IllegalArgumentException("Start time and end time are required for FULL_DAY leave.");
//            }
//        }
//        log.info("Processing leave request: startTime=" + leaveInput.getStartTime() + ", endTime=" + leaveInput.getEndTime());
//
//        User user = userRepository.findById(leaveInput.getUserId())
//                .orElseThrow(() -> new RuntimeException("User not found"));
//
//        LocalDate startDate = leaveInput.getStartTime();
//        LocalDate endDate = leaveInput.getEndTime();
//
//        if (startDate == null) {
//            log.error("Start date is null");
//        }
//        if (endDate == null) {
//            log.error("End date is null");
//        }
//
//        if (startDate.isAfter(endDate)) {
//            throw new RuntimeException("Leave start date should be before the leave end date!");
//        }
//
//        log.info("Checking existing leaves for user={} between {} and {}",
//                leaveInput.getUserId(), startDate.atStartOfDay(), endDate.atTime(LocalTime.MAX));
//
//
//        List<Leaves> existingLeaves = leaveRepository.findOverlappingLeaves(leaveInput.getUserId(), startDate.atStartOfDay(), endDate.atTime(LocalTime.MAX));
//
//        if (!existingLeaves.isEmpty()) {
//            throw new RuntimeException("Leave request already exists for this day.");
//        }
//
//        Optional<Shift> existingShift = shiftRepository.findByUserIdAndShiftStartDate(
//                leaveInput.getUserId(), startDate
//        );
//
//        if (existingShift.isPresent()) {
//            Shift shift = existingShift.get();
//            LocalDateTime shiftStart = shift.getShiftStartTime();
//            LocalDateTime shiftEnd = shift.getShiftEndTime();
//
//            if (EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
//                throw new RuntimeException("User is scheduled for a shift on this day and cannot take a full-day leave.");
//            }
//
//            if (startDate.atStartOfDay().isBefore(shiftEnd) && endDate.atTime(LocalTime.MAX).isAfter(shiftStart)) {
//                throw new RuntimeException("User is scheduled for a shift at this time. Half-day leave cannot fully overlap.");
//            }
//        }
//
//        Leaves leave = new Leaves();
//        leave.setLeaveType(leaveInput.getLeaveType());
//        leave.setStartTime(startDate.atStartOfDay());
//
//        if (EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType())) {
//            leave.setEndTime(startDate.atStartOfDay().withSecond(0).withNano(0));
//        } else {
//            leave.setEndTime(endDate.atTime(LocalTime.MAX).withSecond(0).withNano(0));
//        }
//
//        leave.setPurpose(leaveInput.getPurpose());
//        leave.setPetrolPumpId(leaveInput.getPetrolPumpId());
//        leave.setStatus(EfuelConstants.PENDING);
//        leave.setCreatedDate(new Date());
//        leave.setUser(user);
//        leaveRepository.save(leave);
//
//        AttendanceDetails attendance = new AttendanceDetails();
//        attendance.setUser(user);
//        attendance.setLeave(leave);
//
//        attendance.setStartDate(leave.getStartTime());
//        attendance.setStatus(EfuelConstants.PENDING);
//
//        if (EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType())) {
//            attendance.setEndDate(startDate.atStartOfDay().withSecond(0).withNano(0));
//        } else {
//            attendance.setEndDate(endDate.atTime(LocalTime.MAX).withSecond(0).withNano(0));
//        }
//
//        attendanceDetailsRepository.save(attendance);
//        try {
//            sendLeaveNotification(user, leaveInput);
//        } catch (Exception e) {
//            log.error("Failed to send leave notification", e);
//            throw new RuntimeException("Failed to send leave notification: " + e.getMessage(), e);
//        }
//
//        log.info("Leave & Attendance Saved: " + leave.getStatus());
//    }


    @Transactional
    public void requestLeave(LeaveInput leaveInput) {
        if (leaveInput == null) {
            throw new IllegalArgumentException("Leave request cannot be null.");
        }

        if (!EfuelConstants.FIRST_HALF.equals(leaveInput.getLeaveType()) &&
                !EfuelConstants.SECOND_HALF.equals(leaveInput.getLeaveType()) &&
                !EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
            throw new IllegalArgumentException("Invalid leave type. Use 'HALF_DAY' or 'FULL_DAY'.");
        }

        if (EfuelConstants.FIRST_HALF.equals(leaveInput.getLeaveType()) && EfuelConstants.SECOND_HALF.equals(leaveInput.getLeaveType())) {
            if (leaveInput.getEndTime() != null && !leaveInput.getStartTime().isEqual(leaveInput.getEndTime())) {
                throw new IllegalArgumentException("For HALF_DAY leave, start time and end time must be the same.");
            }
            leaveInput.setEndTime(leaveInput.getStartTime());
        }

        if (EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
            if (leaveInput.getStartTime() == null || leaveInput.getEndTime() == null) {
                throw new IllegalArgumentException("Start time and end time are required for FULL_DAY leave.");
            }
        }
        log.info("Processing leave request: startTime=" + leaveInput.getStartTime() + ", endTime=" + leaveInput.getEndTime());

        User user = userRepository.findById(leaveInput.getUserId())
                .orElseThrow(() -> new RuntimeException("User not found"));

        LocalDate startDate = leaveInput.getStartTime();
        LocalDate endDate = leaveInput.getEndTime();

        if (startDate == null) {
            log.error("Start date is null");
        }
        if (endDate == null) {
            log.error("End date is null");
        }

        if (startDate.isAfter(endDate)) {
            throw new RuntimeException("Leave start date should be before the leave end date!");
        }

        log.info("Checking existing leaves for user={} between {} and {}",
                leaveInput.getUserId(), startDate.atStartOfDay(), endDate.atTime(LocalTime.MAX));


        List<Leaves> existingLeaves = new ArrayList<>();

        if (EfuelConstants.FULL_DAY.equalsIgnoreCase(leaveInput.getLeaveType())){
            existingLeaves = leaveRepository.findOverlappingLeaves(leaveInput.getUserId(), startDate.atStartOfDay(), endDate.atTime(LocalTime.MAX));
        }

        if (EfuelConstants.FIRST_HALF.equalsIgnoreCase(leaveInput.getLeaveType())){
            existingLeaves = leaveRepository.findHalfDayOverlappingLeaves(leaveInput.getUserId(), startDate.atStartOfDay(), endDate.atTime(LocalTime.MAX), EfuelConstants.FIRST_HALF);
        }

        if (EfuelConstants.SECOND_HALF.equalsIgnoreCase(leaveInput.getLeaveType())){
            existingLeaves = leaveRepository.findHalfDayOverlappingLeaves(leaveInput.getUserId(), startDate.atStartOfDay(), endDate.atTime(LocalTime.MAX), EfuelConstants.SECOND_HALF);
        }

        if (!existingLeaves.isEmpty()) {
            throw new RuntimeException("Leave request already exists for this day.");
        }

        Optional<Shift> existingShift = shiftRepository.findByUserIdAndShiftStartDate(
                leaveInput.getUserId(), startDate
        );

        if (existingShift.isPresent()) {
            Shift shift = existingShift.get();
            LocalDateTime shiftStart = shift.getShiftStartTime();
            LocalDateTime shiftEnd = shift.getShiftEndTime();

            if (EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType())) {
                throw new RuntimeException("User is scheduled for a shift on this day and cannot take a full-day leave.");
            }

            if (startDate.atStartOfDay().isBefore(shiftEnd) && endDate.atTime(LocalTime.MAX).isAfter(shiftStart)) {
                throw new RuntimeException("User is scheduled for a shift at this time. Half-day leave cannot fully overlap.");
            }
        }

        Leaves leave = new Leaves();
        leave.setLeaveType(leaveInput.getLeaveType());
        leave.setStartTime(startDate.atStartOfDay());

        if (EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType())) {
            leave.setEndTime(startDate.atStartOfDay().withSecond(0).withNano(0));
        } else {
            leave.setEndTime(endDate.atTime(LocalTime.MAX).withSecond(0).withNano(0));
        }

        leave.setPurpose(leaveInput.getPurpose());
        leave.setPetrolPumpId(leaveInput.getPetrolPumpId());
        leave.setStatus(EfuelConstants.PENDING);
        leave.setCreatedDate(new Date());
        leave.setUser(user);
        leaveRepository.save(leave);

        AttendanceDetails attendance = new AttendanceDetails();
        attendance.setUser(user);
        attendance.setLeave(leave);

        attendance.setStartDate(leave.getStartTime());
        attendance.setStatus(EfuelConstants.PENDING);

        if (EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType())) {
            attendance.setEndDate(startDate.atStartOfDay().withSecond(0).withNano(0));
        } else {
            attendance.setEndDate(endDate.atTime(LocalTime.MAX).withSecond(0).withNano(0));
        }

        attendanceDetailsRepository.save(attendance);
        try {
            sendLeaveNotification(user, leaveInput);
        } catch (Exception e) {
            log.error("Failed to send leave notification", e);
            throw new RuntimeException("Failed to send leave notification: " + e.getMessage(), e);
        }

        log.info("Leave & Attendance Saved: " + leave.getStatus());
    }



    @Transactional(rollbackOn = Exception.class)
    public void sendLeaveNotification(User user, LeaveInput leaveInput) {
        NotificationDetails notificationDetails = new NotificationDetails();
        notificationDetails.setTitle("Leave Request Submitted");
        notificationDetails.setSubject("Hi " + user.getFullName() + ", your leave request has been submitted.");
        notificationDetails.setNotificationType("LEAVE");
        notificationDetails.setStatus(EfuelConstants.PENDING);
        notificationDetails.setPetrolPumpId(leaveInput.getPetrolPumpId());
        notificationDetailsRepository.save(notificationDetails);

        Integer roleId = user.getRole().getId();
        List<Integer> targetRoleId = new ArrayList<>();

        if (roleId == 1 || roleId == 2) {
            targetRoleId.add(3); // Notify Admin
        }
//        if (roleId == 2) {
//            targetRoleId = List.of(2,3); // Notify Admin
//        }

        if (targetRoleId == null) {
            log.warn("No target role defined for user role {}", roleId);
            return;
        }

//        LocalDateTime today = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();

        List<User> recipients = new ArrayList<>();

        if (user.getRole().getId() == 2) {
            // ✅ Customer Attendant raised leave
            recipients.addAll(userRepository.findAdminsForNotification(leaveInput.getPetrolPumpId()));
//            recipients.addAll(userRepository.findManagersForNotification(leaveInput.getPetrolPumpId()));
        } else if (user.getRole().getId() == 1) {
            // ✅ Manager raised leave
            recipients.addAll(userRepository.findAdminsForNotification(leaveInput.getPetrolPumpId()));
        }

        if (recipients == null || recipients.isEmpty()) {
            log.warn("No recipients found with role {} at petrolPumpId {}", targetRoleId, leaveInput.getPetrolPumpId());
            return;
        }

        for (User recipient : recipients) {
            NotificationRequestNew notification = new NotificationRequestNew();
            notification.setTitle("Leave Request Submitted");
            notification.setBody("Hi " + recipient.getFullName() + ", a leave request has been submitted by " + user.getFullName());

            List<String> deviceTokens = Stream.of(recipient.getDeviceId())
                    .filter(Objects::nonNull)
                    .collect(Collectors.toList());

            if (deviceTokens.isEmpty()) {
                log.warn("No valid device tokens for user {}", recipient.getFullName());
                continue;
            }

            notification.setDeviceTokens(deviceTokens);
            notification.setData(Map.of(
                    "action","Leave Request Submitted",
                    "leaveType", leaveInput.getLeaveType(),
                    "status", EfuelConstants.PENDING,
                    "userId", String.valueOf(user.getId()),
                    "notificationId", String.valueOf(notificationDetails.getId())
            ));

            UserNoticeMapping mapping = new UserNoticeMapping();
            mapping.setReceiverId(recipient.getId());
            mapping.setSenderId(user.getId());
            mapping.setNotificationId(notificationDetails.getId());
            mapping.setIsRead(false);
            userNoticeMappingRepository.save(mapping);

            String result = PushNotificationService.sendNotificationToMultipleDevices(notification);
        }
    }



    @Override
    public void deleteByLeaveId(Integer leaveId) {
        Leaves leave = leaveRepository.findById(leaveId)
                .orElseThrow(() -> new RuntimeException("Leave record not found for ID: " + leaveId));
        if (!"PENDING".equalsIgnoreCase(leave.getStatus())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "You should not delete this leave record.");
        }
        leave.setActive(false);
        Leaves deletedLeave = leaveRepository.save(leave);
        AttendanceDetails attendanceDetails = (AttendanceDetails) attendanceDetailsRepository.findByLeaveId(deletedLeave.getId()).orElseThrow(()-> new RuntimeException("Attendance record not found for leave ID: " + leaveId));
        attendanceDetailsRepository.delete(attendanceDetails);
        log.info("Leave record deleted for leave ID: " + leaveId);
    }


    @Override
    public void deleteByUserId(Integer userId) {
        List<Leaves> leaves = leaveRepository.findByUserId(userId);
        if (leaves.isEmpty()) {
            throw new RuntimeException("No leave records found for user ID: " + userId);
        }

        for (Leaves leave : leaves) {
            if (!"PENDING".equalsIgnoreCase(leave.getStatus())) {
                throw new RuntimeException("Cannot delete leave record with ID: " + leave.getId() + " as it is not in pending status.");
            }
            attendanceDetailsRepository.deleteByLeaveId(leave.getId());
            leave.setActive(false);
            leaveRepository.save(leave);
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
                .id(attendance.getId())
                .status(attendance.getStatus())
                .startDate(attendance.getStartDate().format(formatter))
                .endDate(attendance.getEndDate() != null ? attendance.getEndDate().format(formatter) : null)
                .build();
    }

    public List<ShiftResponse> getShiftDetailsByDate(Integer userId, String startDate) {
        try {
            DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

            LocalDateTime startLocalDateTime = LocalDateTime.parse(startDate, inputFormatter);
            LocalDateTime endLocalDateTime = null;

            List<Shift> shifts = shiftRepository.findShiftsByUserAndStartDate(userId, startLocalDateTime);

            return shifts.stream()
                    .filter(shift -> "PRESENT".equalsIgnoreCase(shift.getStatus()) || "Ongoing".equalsIgnoreCase(shift.getStatus()))
                    .map(this::createShiftResponse)
                    .collect(Collectors.toList());

        } catch (DateTimeParseException e) {
            throw new RuntimeException("Invalid date format. Please use 'dd-MM-yyyy HH:mm'.");
        }
    }

    public List<LeaveResponse> getLeaves(Integer userId, LocalDate startDate, LocalDate endDate, String status) {
        log.info("Fetching leaves with parameters: userId={}, startDate={}, endDate={}, status={}", userId, startDate, endDate, status);

        if (endDate == null) {
            endDate = startDate;
        }
        LocalDateTime startDateTime = startDate.atStartOfDay();
        LocalDateTime endDateTime = endDate.plusDays(1).atStartOfDay();

        log.info("Converted date range: startDateTime={}, endDateTime={}", startDateTime, endDateTime);

        log.info("Executing query with parameters: userId={}, startDateTime={}, endDateTime={}, status={}", userId, startDateTime, endDateTime, status);

        List<Leaves> leaves = leaveRepository.findLeavesByFilters(userId, startDateTime, endDateTime, status);

        log.info("Leaves fetched: {}", leaves);

        if (leaves.isEmpty()) {
            log.info("No leaves found for the given parameters.");
        }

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

        if (!admin.getRole().getRoleName().equals(Roles.ADMIN)) {
            throw new RuntimeException("User is not authorized to approve leaves.");
        }

        if (approve) {
            leave.setStatus(EfuelConstants.LEAVE);
            leave.setRemarks(null);
        } else {
            if (remarks == null || remarks.isEmpty()) {
                throw new RuntimeException("Remarks are mandatory for rejection.");
            }
            leave.setStatus(EfuelConstants.REJECTED);
            leave.setRemarks(remarks);
        }

        leaveRepository.save(leave);
        AttendanceDetails attendance = (AttendanceDetails) attendanceDetailsRepository.findByLeaveId(leaveId)
                .orElseThrow(() -> new RuntimeException("Attendance details not found for leave ID: " + leaveId));

        attendance.setStatus(approve ? EfuelConstants.LEAVE : EfuelConstants.REJECTED);
        // store date dd-MM-yyyy format in string in setDate()
        attendance.setDate(leave.getStartTime().format(DateTimeFormatter.ofPattern("dd-MM-yyyy")));
        attendanceDetailsRepository.save(attendance);
        User targetUser = leave.getUser();
        if (targetUser == null) {
            throw new RuntimeException("User associated with the leave not found.");
        }
        sendLeaveDecisionNotification(leave, targetUser, approve, remarks);

        log.info("Leave Status Updated: " + leave.getStatus());
    }


    private void sendLeaveDecisionNotification(Leaves leave, User admin, boolean approved, String remarks) {
        User requester = leave.getUser();
        String statusText = approved ? "Approved" : "Rejected";
        String message = approved
                ? "Your leave request has been approved."
                : "Your leave request has been rejected. Remarks: " + remarks;

        // Save notification
        NotificationDetails notification = new NotificationDetails();
        notification.setTitle("Leave Request " + statusText);
        notification.setSubject(message);
        notification.setNotificationType("LEAVE");
        notification.setStatus(EfuelConstants.PENDING);
        notification.setPetrolPumpId(leave.getPetrolPumpId());
        notificationDetailsRepository.save(notification);

        // Save user-notice mapping
        UserNoticeMapping mapping = new UserNoticeMapping();
        mapping.setSenderId(admin.getId());
        mapping.setReceiverId(requester.getId());
        mapping.setNotificationId(notification.getId());
        mapping.setIsRead(false);
        userNoticeMappingRepository.save(mapping);

        // Send Push Notification
        if (requester.getDeviceId() != null && !requester.getDeviceId().isEmpty()) {
            NotificationRequestNew pushRequest = new NotificationRequestNew();
            pushRequest.setTitle("Leave Request " + statusText);
            pushRequest.setBody(message);
            pushRequest.setDeviceTokens(List.of(requester.getDeviceId()));
            Map<String, String> data = new HashMap<>();
            data.put("action","LEAVE"+ statusText.toUpperCase());
            data.put("leaveId", leave.getId().toString());
            data.put("status", leave.getStatus());
            data.put("notificationId", notification.getId().toString());
            pushRequest.setData(data);

            try {
                String result = PushNotificationService.sendNotificationToMultipleDevices(pushRequest);
                log.info("Push notification sent to user {}: {}", requester.getId(), result);
            } catch (Exception e) {
                log.error("Failed to send push notification to user {}: {}", requester.getId(), e.getMessage());
            }
        } else {
            log.warn("No device ID for user {}, skipping push notification.", requester.getId());
        }
    }

    public void updateByLeaveId(Integer leaveId, LeaveInput leaveInput) {
        Leaves leave = leaveRepository.findById(leaveId)
                .orElseThrow(() -> new RuntimeException("Leave record not found"));

        if (!"PENDING".equalsIgnoreCase(leave.getStatus())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Leave record cannot be updated as it is not in pending status.");
        }

        if (EfuelConstants.HALF_DAY.equals(leaveInput.getLeaveType())) {
            leaveInput.setEndTime(leaveInput.getStartTime());
        }

        if (EfuelConstants.FULL_DAY.equals(leaveInput.getLeaveType()) && leaveInput.getEndTime() == null) {
            throw new IllegalArgumentException("End time is required for FULL_DAY leave.");
        }

        updateLeaveFieldsWithoutUserId(leave, leaveInput);

        leave.setStartTime(leaveInput.getStartTime().atStartOfDay().withSecond(0).withNano(0));
        leave.setEndTime(leaveInput.getEndTime().atStartOfDay().withSecond(0).withNano(0));

        leaveRepository.save(leave);

        updateAttendanceDetails(leaveId, leaveInput);
    }

    private void updateAttendanceDetails(Integer leaveId, LeaveInput leaveInput) {
        AttendanceDetails attendanceDetails = (AttendanceDetails) attendanceDetailsRepository.findByLeaveId(leaveId)
                .orElseThrow(() -> new RuntimeException("Attendance details record not found"));

        attendanceDetails.setStartDate(leaveInput.getStartTime().atStartOfDay());
        attendanceDetails.setEndDate(leaveInput.getEndTime().atStartOfDay().withSecond(0).withNano(0));

        attendanceDetailsRepository.save(attendanceDetails);
    }

    private void updateLeaveFieldsWithoutUserId(Leaves leave, LeaveInput leaveInput) {
        leave.setLeaveType(leaveInput.getLeaveType());
        leave.setStartTime(leaveInput.getStartTime().atStartOfDay());
        leave.setEndTime(leaveInput.getEndTime().atStartOfDay());
        leave.setPurpose(leaveInput.getPurpose());
    }

    @Transactional
    public CombinedPendingRequestsResponse getPendingLeaveRequestsAndFuelUpdateRequest(Integer petrolPumpId) {
        List<Leaves> pendingLeaves = leaveRepository.findByStatusAndPetrolPumpId(EfuelConstants.PENDING, petrolPumpId);
        List<PendingFuelApprovalResponse> responses = fuelApprovalRepository.getPendingFuelApproval(petrolPumpId);

        List<PendingLeaveResponse> leaveResponses = new ArrayList<>();

        if (CollectionUtils.isNotEmpty(pendingLeaves)) {
            leaveResponses = pendingLeaves.stream()
                    .filter(leave -> leave.getCreatedDate() != null)
                    .sorted((l1, l2) -> l2.getCreatedDate().compareTo(l1.getCreatedDate())) // latest first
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

        return new CombinedPendingRequestsResponse(leaveResponses, responses);
    }

    private ShiftResponse createShiftResponse(Shift shift) {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

        String shiftStartTime = shift.getShiftStartTime() != null ? shift.getShiftStartTime().format(formatter) : null;
        String shiftEndTime = shift.getShiftEndTime() != null ? shift.getShiftEndTime().format(formatter) : null;
        String shiftStartDay = shift.getShiftStartTime() != null ? shift.getShiftStartTime().getDayOfWeek().toString() : null;
        String shiftEndDay = shift.getShiftEndTime() != null ? shift.getShiftEndTime().getDayOfWeek().toString() : null;
        String shiftStartSelfie = shift.getShiftStartSelfie() != null ? shift.getShiftStartSelfie() : null;
        String shiftEndSelfie = shift.getShiftEndSelfie() != null ? shift.getShiftEndSelfie() : null;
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

//    public Map<String, Object> getValuesByKey(String key, Integer petrolPumpId) {
//        Map<String, Object> result = new LinkedHashMap<>();
//        Set<String> combinedValues = new LinkedHashSet<>();
//
//        if (key == null || key.trim().isEmpty()) {
//            List<Dropdown> dropdowns = dropDownRepository.findAll();
//            for (Dropdown dropdown : dropdowns) {
//                result.put(dropdown.getKey(), cleanValue(dropdown.getValue()));
//            }
//        } else {
//            if ("payment_type".equalsIgnoreCase(key)) {
//                petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, petrolPumpId).ifPresentOrElse(pump -> {
//                    result.put("key", key);
//                    result.put("values", cleanValue(pump.getValue()));
//                }, () -> {
//                    throw new RuntimeException("Payment types not found for petrol pump ID: " + petrolPumpId);
//                });
//
//            } else {
//                dropDownRepository.findByKey(key).ifPresent(global -> {
//                    String[] values = cleanValue(global.getValue()).split(",");
//                    Arrays.stream(values).map(String::trim).forEach(combinedValues::add);
//                });
//
//                petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, petrolPumpId).ifPresent(pump -> {
//                    String[] values = cleanValue(pump.getValue()).split(",");
//                    Arrays.stream(values).map(String::trim).forEach(combinedValues::add);
//                });
//
//                if (combinedValues.isEmpty()) {
//                    throw new RuntimeException("Key not found in any dropdown table");
//                }
//
//                result.put("key", key);
//                result.put("values", String.join(",", combinedValues));
//            }
//        }
//
//        return result;
//    }
//
//    private String cleanValue(String value) {
//        return value == null ? "" : value.replace("\n", "").replace("\r", "").trim();
//    }


    public Map<String, Object> getValuesByKey(String key, Integer petrolPumpId) {
        Map<String, Object> result = new LinkedHashMap<>();

        if (key == null || key.trim().isEmpty()) {
            // Fetch all global keys
            List<Dropdown> globalDropdowns = dropDownRepository.findAll();

            for (Dropdown global : globalDropdowns) {
                Set<String> combinedValues = new LinkedHashSet<>();

                // Add global values
                String[] globalValues = cleanValue(global.getValue()).split(",");
                Arrays.stream(globalValues).map(String::trim).forEach(combinedValues::add);

                // Add petrol pump specific values (if present for same key)
                petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(global.getKey(), petrolPumpId)
                        .ifPresent(pump -> {
                            String[] pumpValues = cleanValue(pump.getValue()).split(",");
                            Arrays.stream(pumpValues).map(String::trim).forEach(combinedValues::add);
                        });

                // Put into result
                result.put(global.getKey(), String.join(",", combinedValues));
            }

        } else {
            if ("payment_type".equalsIgnoreCase(key)) {
                petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, petrolPumpId).ifPresentOrElse(pump -> {
                    result.put("key", key);
                    result.put("values", cleanValue(pump.getValue()));
                }, () -> {
                    throw new RuntimeException("Payment types not found for petrol pump ID: " + petrolPumpId);
                });

            } else {
                Set<String> combinedValues = new LinkedHashSet<>();

                // Global values
                dropDownRepository.findByKey(key).ifPresent(global -> {
                    String[] values = cleanValue(global.getValue()).split(",");
                    Arrays.stream(values).map(String::trim).forEach(combinedValues::add);
                });

                // Pump-specific values
                petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, petrolPumpId).ifPresent(pump -> {
                    String[] values = cleanValue(pump.getValue()).split(",");
                    Arrays.stream(values).map(String::trim).forEach(combinedValues::add);
                });

                if (combinedValues.isEmpty()) {
                    throw new RuntimeException("Key not found in any dropdown table");
                }

                result.put("key", key);
                result.put("values", String.join(",", combinedValues));
            }
        }

        return result;
    }

    private String cleanValue(String value) {
        return value == null ? "" : value.replace("\n", "").replace("\r", "").trim();
    }

    @Override
    public ByteArrayInputStream generateAdvanceSalaryExcel(Integer petrolPumpId, LocalDateTime fromDate, LocalDateTime toDate) throws Exception {
        List<AdvanceSalaryResponse> responses = advanceSalaryRepository
                .findByPetrolPumpIdAndDateRange(petrolPumpId, fromDate, toDate);

        if (CollectionUtils.isEmpty(responses)){
            throw new RuntimeException(EfuelConstants.NO_ADVANCE_SALARY_RECORDS_FOUND_FOR_THE_GIVEN_DATE_RANGE);
        }

        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Advance Salary");

            String[] headers = {
                    "ID", "User Name", "User ID", "Petrol Pump ID",
                    "Requested Amount", "Requested Date", "Purpose",
                    "Status", "Remarks"
            };

            CellStyle headerStyle = workbook.createCellStyle();
            Font font = workbook.createFont();
            font.setBold(true);
            headerStyle.setFont(font);

            Row headerRow = sheet.createRow(0);
            for (int i = 0; i < headers.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(headers[i]);
                cell.setCellStyle(headerStyle);
            }

            SimpleDateFormat dateFormat = new SimpleDateFormat("dd-MM-yyyy");
            int rowIdx = 1;
            for (AdvanceSalaryResponse res : responses) {
                Row row = sheet.createRow(rowIdx++);

                row.createCell(0).setCellValue(res.getId());
                row.createCell(1).setCellValue(res.getUserName());
                row.createCell(2).setCellValue(res.getUserId());
                row.createCell(3).setCellValue(res.getPetrolPumpId());
                row.createCell(4).setCellValue(res.getRequestedAmount() != null ? res.getRequestedAmount() : 0.0);
                row.createCell(5).setCellValue(res.getRequestedDate() != null ? dateFormat.format(res.getRequestedDate()) : "");
                row.createCell(6).setCellValue(res.getPurpose() != null ? res.getPurpose() : "");
                row.createCell(7).setCellValue(res.getStatus() != null ? res.getStatus() : "");
                row.createCell(8).setCellValue(res.getRemarks() != null ? res.getRemarks() : "");
            }

            workbook.write(out);
            return new ByteArrayInputStream(out.toByteArray());
        }
    }

@Override
public Map<String, Object> getUserAttendanceStatusByMonth(Integer userId, Integer year, String monthName) {
    try {
        if (userId == null || year == null || monthName == null || monthName.isBlank()) {
            throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
        }

        Month month;
        try {
            month = Month.valueOf(monthName.toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new RuntimeException("Invalid month name: " + monthName);
        }

        Map<String, String> statusMap = new HashMap<>();
        DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");

        LocalDate firstDay = LocalDate.of(year, month, 1);
        LocalDate lastDay = firstDay.withDayOfMonth(firstDay.lengthOfMonth());

        LocalDateTime startOfMonth = firstDay.atStartOfDay();
        LocalDateTime endOfMonth = lastDay.atTime(23, 59, 59);
        List<AttendanceDetails> attendanceList = attendanceDetailsRepository
                .findByUserIdAndStartDateBetween(userId, startOfMonth, endOfMonth);

        for (AttendanceDetails att : attendanceList) {
            if (att.getStartDate() != null) {
                String dateStr = att.getStartDate().toLocalDate().format(dateFormatter);
                String status = ("Present".equalsIgnoreCase(att.getStatus()) || "Ongoing".equalsIgnoreCase(att.getStatus()))
                        ? "Present" : null;

                if (status != null) {
                    statusMap.put(dateStr, status);
                }
            }
        }

        List<Leaves> leavesList = leaveRepository
                .findByUserIdAndStartTimeBetween(userId, startOfMonth, endOfMonth);

        for (Leaves leave : leavesList) {
            LocalDate start = leave.getStartTime().toLocalDate();
            LocalDate end = leave.getEndTime().toLocalDate();

            while (!start.isAfter(end)) {
                if (!start.isBefore(firstDay) && !start.isAfter(lastDay)) {
                    String dateStr = start.format(dateFormatter);
                    if (!statusMap.containsKey(dateStr)) {
                        if(leave.getStatus().equalsIgnoreCase(EfuelConstants.PENDING)){
                            statusMap.put(dateStr, "Leave Applied");
                        }
                        if (leave.getStatus().equalsIgnoreCase(EfuelConstants.LEAVE)) {
                            statusMap.put(dateStr,"Leave");
                        }
                    }
                }
                start = start.plusDays(1);
            }
        }

        List<Map<String, String>> statusList = statusMap.entrySet().stream()
                .map(entry -> {
                    Map<String, String> map = new HashMap<>();
                    map.put("date", entry.getKey());
                    map.put("status", entry.getValue());
                    return map;
                })
                .sorted(Comparator.comparing(m -> m.get("date")))
                .toList();

        Map<String, Object> result = new HashMap<>();
        result.put("userId", userId);
        result.put("year", year);
        result.put("month", monthName);
        result.put("statusList", statusList);

        return Map.of(
                EfuelConstants.MESSAGE, "attendance details",
                "data", result,
                EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
        );
    } catch (Exception e) {
        log.error("Error on getting attendance details: {}", e.getMessage());
        throw e;
    }
}


}