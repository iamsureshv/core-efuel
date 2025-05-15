package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class DGFuelingResponse {
    private String createdDate;
    private Integer expenseId;
    private Integer userId;
    private String createdBy;
    private Double volume;
    private Double amount;
    private String status;

    public DGFuelingResponse(String formattedDate, Integer id, String createdBy, Double totalAmount, String status) {
    }
}
