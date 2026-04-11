package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

import java.time.LocalDate;
import java.util.Date;

@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@ToString
public class AdvanceSalaryResponse {
    private Integer id;
    private String userName;
    private Integer userId;
    private Integer petrolPumpId;
    private Double requestedAmount;
    private Double approvedAmount;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy")
    private LocalDate requestedDate;
    private String purpose;
    private String status;
    private String remarks;


//    public AdvanceSalaryResponse(String userName, Double requestedAmount) {
//        this.userName = userName;
//        this.requestedAmount = requestedAmount;
//    }
}
