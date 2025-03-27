package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Date;

@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
public class AdvanceSalaryResponse {
    private Integer id;
    private String userName;
    private Integer userId;
    private Double requestedAmount;
    private Date requestedDate;
    private String purpose;
    private String status;
    private String remarks;
}
