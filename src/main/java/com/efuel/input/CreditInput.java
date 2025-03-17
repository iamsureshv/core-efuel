package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditInput {
    private String driverFullName;
    private String vehicleNumber;
    private String createdBy;
    private Integer customerId;
    private String createdByEmailId;

}
