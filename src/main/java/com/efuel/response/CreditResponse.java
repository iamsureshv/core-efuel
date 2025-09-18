package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.*;

import java.time.LocalDateTime;
import java.util.Date;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditResponse {
    private String driverFullName;
    private String vehicleNumber;
    private String createdBy;
    private Integer assignedToUserId;
    private Integer petrolPumpId;
    private String customerName;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH-MM")
    private LocalDateTime approvedDate;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH-MM")
    private LocalDateTime createdDate;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH-MM")
    private LocalDateTime completedDate;
}
