package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.util.Date;

@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter

public class AdvanceSalaryResponse {
    private Integer id;
    private String userName;
    private Integer userId;
    private Integer petrolPumpId;
    private Double requestedAmount;
    private Double approvedAmount;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy")
    private LocalDateTime requestedDate;
    private String purpose;
    private String status;
    private String remarks;


    public AdvanceSalaryResponse(String userName, Double requestedAmount) {
        this.userName = userName;
        this.requestedAmount = requestedAmount;
    }
}
