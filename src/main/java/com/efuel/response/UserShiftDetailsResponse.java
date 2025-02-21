package com.efuel.response;

import lombok.*;

import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserShiftDetailsResponse {
    private Integer userId;
    private List<AttendanceDetailsResponse> attendanceDetails;
    private List<ShiftResponse> shifts;
    private List<LeaveResponse> leaves;
}
