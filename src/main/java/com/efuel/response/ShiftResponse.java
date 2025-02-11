package com.efuel.response;

import com.efuel.model.Location;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ShiftResponse {
    private String shiftStartTime;
    private String shiftEndTime;
    private String status;
    private String month;
    private String shiftStartDay;
    private String shiftEndDay;
    private String shiftStartSelfie;
    private String shiftEndSelfie;
    private String latitude;
    private String longitude;
    private List<LeaveResponse> leaves;

}
