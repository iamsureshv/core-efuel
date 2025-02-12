package com.efuel.response;

import com.efuel.model.Location;
import lombok.*;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ShiftResponse {
    private Integer shiftId;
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
