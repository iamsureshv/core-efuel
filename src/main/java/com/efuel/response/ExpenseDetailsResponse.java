package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ExpenseDetailsResponse {
    private Integer id;
    private String title;
    private Double amount;
    private String description;
    private String expenseDate;
    private String billImage;
    private String billImageFile;


}
