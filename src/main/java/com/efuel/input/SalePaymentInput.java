package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.web.multipart.MultipartFile;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SalePaymentInput {
    private String paymentType;
    private Double amount;
    private Double carryForward;
    private MultipartFile paymentImage;
    private String utrNo;
}
