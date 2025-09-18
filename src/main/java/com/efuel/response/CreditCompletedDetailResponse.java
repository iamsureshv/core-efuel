package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditCompletedDetailResponse {
    private String customerName;
    private String createdBy;
    private Integer petrolPumpId;
    private Integer assignedToUserId;
    private String assignedToUserName;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:MM")
    private LocalDateTime createdDate;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:MM")
    private LocalDateTime approvedDate;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:MM")
    private LocalDateTime completedDate;
    private String driverPhoto;
    private String receiptPhoto;
    private List<VehicleDetailResponse> vehicleDetails;
}
