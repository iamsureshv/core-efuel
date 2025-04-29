package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class StockData {
    private Integer tankNumber;
    private Double openingStock;
    private Double receipt;
    private Double closingStock;

}
