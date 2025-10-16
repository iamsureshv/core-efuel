package com.efuel.response;

import com.efuel.model.FuelType;
import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class FuelCreditResponse {
    private FuelType fuel_type;
    private Double quantity;
    private Double creditAmount;
}
