package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SalesPaymentResponse {

    private String paymentType;
    private Double carryForward;
    private Double amount;
    private Double utrNo;
    private String paymentImage;
    private String paymentImageFile;
}
