package com.efuel.response;

import com.efuel.model.FuelType;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelCreditResponse {
    private FuelType fuel_type;
    private Double quantity;
    private Double creditAmount;
}
