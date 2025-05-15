package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class UpiPaymentInput {
    private String paymentType;
    private String upi;
    private Double amount;
    private Double carryForward;
    private String paymentImage;
}
