package com.efuel.response;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class MediaExpenseResponse {
    private String dgFuelReceipt;
    private String  dgFuelReceiptFile;
    private Double volume;
    private Double totalAmount;
    private Integer expenseId;
}
