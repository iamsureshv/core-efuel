package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;
import java.util.Map;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SalesPaymentResponse {

//    private String paymentType;
//    private Double carryForward;
//    private Double amount;
//    private String utrNo;
//    private String paymentImage;
//    private String paymentImageFile;


    private Integer paymentId;
    private String paymentType;

    // common
    private Double amount;

    // for non-UPI
    private String utrNo;
    private Double carryForward;
    private String paymentImage;

    // only for UPI
    private Map<String, List<UpiPaymentDetailsResponse>> upiBreakup;

//    private Map<String, UpiPaymentDetailsResponse> upiBreakup;
}
