package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditCalculationResponse {

    private List<CreditPaymentResponse> creditPaymentResponses;
    private List<CreditGivenResponse> creditResponses;
    private List<AdvanceSalaryResponse> advanceSalaryResponses;

}
