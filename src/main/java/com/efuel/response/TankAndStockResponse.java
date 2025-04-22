package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class TankAndStockResponse {

    private Integer tankNumber;

    private Double closingStock;

    private Integer stockId;
}
