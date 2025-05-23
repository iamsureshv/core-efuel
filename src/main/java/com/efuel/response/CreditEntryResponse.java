package com.efuel.response;

import lombok.Data;

import java.util.Date;
import java.util.List;

@Data
public class CreditEntryResponse {

    private String creditReqType;
    private String createdBy;
    private Date createdDate;
    private Double totalAmount;
    private List<FuelCreditDetailResponse> fuelDetails;
    private List<ProductDetailResponse> productDetails;
}
