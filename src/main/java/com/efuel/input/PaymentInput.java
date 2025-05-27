package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PaymentInput {

    private Integer id;
    private Integer roleId;
    private String paymentType;
    private Double amount;
    private String transactionNumber;
    private String date;
    private String remark;
    private Integer petrolPumpId;
    private Integer userId;
    private Integer creditCustomerId;
    private String status;
}
