package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.*;

import java.time.LocalDateTime;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class AttendanceDetailsExcelResponse {

    private Integer id;
    private String status;
    private LocalDateTime startDate;
    private LocalDateTime endDate;
    private String date;
    private String fullName;
    private String designation;
}
