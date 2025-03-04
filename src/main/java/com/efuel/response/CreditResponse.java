package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditResponse {
    private String driverFullName;
    private String vehicleNumber;
    private String createdBy;
    private Integer customerId;
}
