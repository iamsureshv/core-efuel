package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class SalesExpensesResponse {
    private List<DGFuelingResponse> dgFuelingResponses;
    private List<OtherExpenseResponse> otherExpenses;
    private List<AdvanceSalaryResponse> advanceSalary;
}
