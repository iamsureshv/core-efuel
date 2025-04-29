package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AddOtherExpensesInput {

    private String title;
    private Double amount;
    private String description;
    private String expenseDate;
    private String billImage;
    private Integer petrolPumpId;
    private Integer userId;
}
