package com.efuel.input;

import lombok.*;

@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
public class ProfitLossExpenseInput {

    private String expenseType;

    private Double expenseAmount;
}
