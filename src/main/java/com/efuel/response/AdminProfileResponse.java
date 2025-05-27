package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AdminProfileResponse {


    private ProfileResponse profileResponse;
    private PetrolPumpResponse petrolPumpResponse;
    private SubscriptionResponse subscriptionResponse;
}
