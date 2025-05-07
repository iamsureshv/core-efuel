package com.efuel.response;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CSODetailResponse {
    private String fuelType;
    private  Double openingStock;
    private  Double receipt;
    private Double Total ;
    private Double sale;
    private Double balance;
    private Double shortage;

}
