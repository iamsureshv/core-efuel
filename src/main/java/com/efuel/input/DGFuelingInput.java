package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DGFuelingInput {
    private Double litre;
    private Double totalAmount;
    private Integer userId;
    private Integer petrolPumpId;

}
