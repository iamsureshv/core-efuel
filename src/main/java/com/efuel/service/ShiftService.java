package com.efuel.service;

import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.model.AttendanceDetails;
import com.efuel.response.AttendanceDetailsResponse;
import com.efuel.response.LeaveResponse;
import com.efuel.response.ShiftResponse;
import com.efuel.response.UserShiftDetailsResponse;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.util.List;

public interface ShiftService {

    ShiftResponse startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    ShiftResponse endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    void requestLeave(LeaveInput leaveInput) throws Exception;

    void deleteByUserId(Integer id);

    List<AttendanceDetails> getAttendanceDetails(Integer userId, String status, String month);

    void deleteByLeaveId(Integer leaveId);

    List<AttendanceDetailsResponse> getLeaveAttendanceDetailsByDate(Integer userId, String date);

    List<ShiftResponse> getShiftDetailsByDate(Integer userId, String startDate, String endDate);

    List<LeaveResponse> getLeaves(Integer userId, LocalDateTime startDate, LocalDateTime endDate, String status);
}
