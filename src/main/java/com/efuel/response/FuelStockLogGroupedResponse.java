package com.efuel.response;

import lombok.*;

import java.util.List;
import java.util.Map;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class FuelStockLogGroupedResponse {
    private Integer id;
    private String date;
    private Map<String, List<TankStockResponse>> fuelTypeMap; // Example: MS, XP95
}
