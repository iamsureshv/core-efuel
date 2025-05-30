package com.efuel.response;

import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class TankStockResponse {
    private Integer tank;
    private Double currentStock;
}
