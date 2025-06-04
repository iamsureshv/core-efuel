package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ClosingAndVariationResponse {

    private Integer tankNo;
    private Double closingVolume;
    private Double variation;
}
