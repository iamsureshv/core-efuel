package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class UserInput {

    private Integer userId;

    private Integer petrolPumpId;

    private String fullName;

    private String mobile;

    private String companyEmail;


}
