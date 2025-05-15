package com.efuel.input;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfitAndLossInput {

    private Integer id;
    private Integer petrolPumpId;
    private String monthYear;
    private Double profitAndLoss;
    private Double dealerMargin;
    private Double expense;
    List<ProfitAndLossDataInput> profitAndLossDataInputs;

}
