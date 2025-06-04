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
    private String expenseType;
    private String title;
    private Double amount;
    private String description;
    private String expenseDate;
    private String billImage;
    private String billImageBase64;
    private String dgFuelReceipt;
    private String dgFuelReceiptBase64;
    private String managerName;


    public String getExpenseDate() {
        if (expenseDate == null || !expenseDate.contains(" ")) {
            return expenseDate;
        }
        return expenseDate.split(" ")[0].replace("-", "/"); // Extract "dd-MM-yyyy"
    }

}
