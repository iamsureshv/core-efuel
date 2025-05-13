package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class OperationHourInput {
    private String shift1Start;
    private String shift1End;
    private String shift2Start;
    private String shift2End;
    private String shift3Start;
    private String shift3End;
}
