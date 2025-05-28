package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SubscriptionResponse {

    private String subscriptionType;

    private String subscriptionStartDate;

    private String subscriptionEndDate;

    private String status;
}
