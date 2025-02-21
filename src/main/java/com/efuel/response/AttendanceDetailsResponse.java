package com.efuel.response;

import lombok.*;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class AttendanceDetailsResponse {
    private String date;
    private String status;
    private List<ShiftResponse> shifts;
    private List<LeaveResponse> leaves;
}
