package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SalesCalculationResponse {
    private Integer salesCalculationId;
    private Double openingBalance;
    private String status;
    private String createdDate;
    private String createdBy;
}
