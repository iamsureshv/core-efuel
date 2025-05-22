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
public class CreditAndPaymentResponse {
    private List<CreditDashboardResponse> creditResponses;
    private List<PaymentDashboardResponse> paymentDashboardResponses;
}
