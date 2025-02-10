package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.*;

import java.time.LocalDateTime;

@Getter
@Setter
@Data
@AllArgsConstructor
@NoArgsConstructor
public class LeaveResponse {
    private String type;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private String purpose;
}
