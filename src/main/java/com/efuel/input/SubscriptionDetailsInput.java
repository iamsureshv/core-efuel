package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SubscriptionDetailsInput {

    private Integer subscriptionReqId;

    private Integer petrolPumpId;

    private String subscriptionStartDate;

    private String subscriptionEndDate;

    private String subscriptionType;

    private Integer superAdminId;


}
