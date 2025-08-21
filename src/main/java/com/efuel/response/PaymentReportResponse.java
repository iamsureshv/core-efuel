package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PaymentReportResponse {

    private Integer paymentId;
    private String status;
    private String fullName;
    private Double amount;
    private String date;
    private String paymentType;
    private String transactionNumber;
    private String remark;
    private String monthYear;

}
