package com.efuel.input;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class CreditCompleteInput {
    private Integer creditId;
    private Double givenQuantity;
    private Double givenLitres;
    private String driverPhoto;
    private String receiptPhoto;
}
