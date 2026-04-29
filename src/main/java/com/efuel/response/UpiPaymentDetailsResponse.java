package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class UpiPaymentDetailsResponse {
    private String paymentType; // PhonePe, Google Pay, Paytm, etc.
    private Integer paymentId;
    private Double amount;
    private Double carryForward;
    private String images;

}
