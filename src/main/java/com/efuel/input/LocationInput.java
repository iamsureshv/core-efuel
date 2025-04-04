package com.efuel.input;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Data
public class LocationInput {
    private String latitude;
    private String longitude;
}
