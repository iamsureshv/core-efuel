package com.efuel.input;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class CreditInput {
    private Integer creditId;
    private String driverFullName;
    private String vehicleNumber;
//    private String createdBy;
    private Integer assignedToUserId;
    private Integer petrolPumpId;
    private Integer customerId;
    private Integer createdByUserId;
    private Double totalAmount;

}
