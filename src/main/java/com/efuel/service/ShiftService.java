package com.efuel.service;

import com.efuel.input.ShiftRequestInput;
import com.efuel.model.Shift;
import com.efuel.response.MultipleImageResponse;
import com.efuel.response.ShiftResponse;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

public interface ShiftService {

    List<ShiftResponse> getShiftsById(Integer id);

    ShiftResponse startShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    ShiftResponse endShift(ShiftRequestInput shiftRequest, MultipartFile shiftSelfie) throws Exception;

    ShiftResponse requestLeave(ShiftRequestInput shiftRequest) throws Exception;

    List<ShiftResponse> getShiftsByMonthAndStatus(String month, String status);

    void deleteByShiftId(Integer id);
}
