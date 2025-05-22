package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PetrolPumpRequest {

    private String petrolPumpName;

    private Integer petrolPumpId;

    private String OMC;

    private  String address;

    private String state;

    private String city;

    private String zipCode;

    private String mobile;

    private Double latitude;

    private Double longitude;

    private String companyEmail;

    private Integer userId;
}
