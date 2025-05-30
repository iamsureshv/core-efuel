package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class MonthWiseRecordResponse {
    private String month;
    private String creditCustomerName;
    private Double creditAmount;
    private Double paymentAmount;

}
