package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditTermsResponse {

    private String startDate;
    private String endDate;
    private String repaymentTerms;
    private Double interestRate;

}
