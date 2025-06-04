package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelStockLogGrResponse {
    private String fuelType;
    private List<FuelOpeningDetailResponse> fuelOpeningDetails;
    private List<ClosingAndVariationResponse> closingAndVariationDetails;
}
