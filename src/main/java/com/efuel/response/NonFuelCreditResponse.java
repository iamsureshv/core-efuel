package com.efuel.response;

import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class NonFuelCreditResponse {
    private String product_name;
    private Double quantity;
    private Double creditAmount;
}
