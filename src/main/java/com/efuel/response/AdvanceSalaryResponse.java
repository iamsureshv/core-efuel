package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Date;

@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@JsonInclude(JsonInclude.Include.NON_NULL)

public class AdvanceSalaryResponse {
    private Integer id;
    private String userName;
    private Integer userId;
    private Integer petrolPumpId;
    private Double requestedAmount;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy")
    private Date requestedDate;
    private String purpose;
    private String status;
    private String remarks;


    public AdvanceSalaryResponse(String userName, Double requestedAmount) {
        this.userName = userName;
        this.requestedAmount = requestedAmount;
    }
}
