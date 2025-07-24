package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditRequestResponse {
    private Integer petrolPumpId;
    private Integer senderId;
    private Boolean isApprovedRequest;

}
