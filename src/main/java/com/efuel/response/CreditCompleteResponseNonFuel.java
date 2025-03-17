package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class CreditCompleteResponseNonFuel extends CreditResponse {
    private Double amount;
    private String driverPhoto;
    private String receiptPhoto;
    private List<ProductDetailResponse> productDetails;
}
