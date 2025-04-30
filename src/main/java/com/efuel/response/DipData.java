package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DipData {
    private Integer tankNumber;
    private Integer id;
    private Double dip;
    private Double waterDip;
}
