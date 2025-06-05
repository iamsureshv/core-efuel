package com.efuel.service;

import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.model.Dropdown;
import com.efuel.response.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;
import java.util.Map;

public interface ShiftService {

    String startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    String endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    void requestLeave(LeaveInput leaveInput) throws Exception;

    void deleteByUserId(Integer id);

    List<AttendanceDetailsResponse> getAttendanceDetails(Integer userId, String status, String month);

    void deleteByLeaveId(Integer leaveId);

    List<ShiftResponse> getShiftDetailsByDate(Integer userId, String startDate, String endDate);

    List<LeaveResponse> getLeaves(Integer userId, LocalDate startDate, LocalDate endDate, String status);

    void approveLeave(Integer id, Integer adminId, boolean approve, String remarks);

    void updateByLeaveId(Integer leaveId, LeaveInput leaveInput);

    CombinedPendingRequestsResponse getPendingLeaveRequestsAndFuelUpdateRequest(Integer petrolPumpId);

    List<Dropdown> getDropDownValues(String keys);

    Map<String, Object> getValuesByKey(String key);

    ByteArrayInputStream generateAdvanceSalaryExcel(Integer petrolPumpId, LocalDateTime fromDate, LocalDateTime toDate) throws Exception;

    Map<String, Object> getUserAttendanceStatusByMonth(Integer userId, Integer year, String monthName);
}
