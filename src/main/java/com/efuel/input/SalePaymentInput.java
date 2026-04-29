package com.efuel.input;

import lombok.*;
import org.springframework.web.multipart.MultipartFile;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class SalePaymentInput {
    private Integer paymentId;
    private String paymentType;
    private Double amount;
    private Double carryForward;
    private String paymentImage;
    private String utrNo;
}
