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
public class CustomerProfileResponse {

    private Integer customerId;
    private String name;
    private Double currentBalance;
    private Double creditLimit;
    private String endDate;
    private String phoneNumber;
    private String address;
    private Double dueAmount;
    private String companyName;
    private String identityProof;
    private String identityProofBase64;
    private String bankCheque;
    private String bankChequeBase64;
    private List<CustomerVehicleResponse> vehicle;
    private CreditTermsResponse creditTerms;

}
