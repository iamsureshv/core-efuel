package com.efuel.response;

import lombok.*;

@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
public class CreditPaymentCustomerResponse {

    private Integer id;
    private String customerName;
    private String managerName;
    private Double amount;
    private String date;
    private String paymentType;
    private String transactionNumber;
//    private String remark;
//    private String monthYear;

}
