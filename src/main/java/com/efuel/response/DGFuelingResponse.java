package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DGFuelingResponse {
    private String createdDate;
    private Integer expenseId;
    private String createdBy;
    private Double amount;
    private String status;
}
