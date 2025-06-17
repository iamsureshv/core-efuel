package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class DropDownUpdateInput {
    private String key;
    private String oldValue;
    private String newValue;
    private Integer pumpId;
}
