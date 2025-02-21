package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.*;

import java.time.LocalDateTime;

@Getter
@Setter
@Data
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class LeaveResponse {
    private Integer leaveId;
    private String type;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private String purpose;
    private  String status;
}
