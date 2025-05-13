package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DipInput {

    private Integer tankNumber;
    private Double dip;
    private Double waterDip;
    private String fuelType;

}
