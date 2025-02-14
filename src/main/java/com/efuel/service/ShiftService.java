package com.efuel.service;

import com.efuel.input.LeaveInput;
import com.efuel.input.ShiftRequestInput;
import com.efuel.response.LeaveResponse;
import com.efuel.response.ShiftResponse;
import com.efuel.response.UserShiftDetailsResponse;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

public interface ShiftService {

    ShiftResponse startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    ShiftResponse endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    void requestLeave(LeaveInput leaveInput) throws Exception;

    void deleteByUserId(Integer id);

    UserShiftDetailsResponse getUserShiftDetails(Integer userId, String status, String month);
}
