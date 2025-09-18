package com.efuel.response;

import lombok.Data;

import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;

@Data
public class CreditEntryResponse {

    private String creditReqType;
    private String createdBy;
    private LocalDateTime createdDate;
    private Double totalAmount;
    private List<FuelCreditDetailResponse> fuelDetails;
    private List<ProductDetailResponse> productDetails;
}
