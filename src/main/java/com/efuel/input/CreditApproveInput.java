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
public class CreditApproveInput {
    private Integer creditId;
    private Integer productId;
    private Integer vehicleId;
    private Double approveQuantity;
    private Double approveLitres;
}
