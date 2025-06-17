package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class EmployeeInput {

    private Integer adminId;

    private Integer employeeId;

    private Integer petrolPumpId;

    private String fullName;

    private String emailId;

    private String phone;

    private String secondaryPhone;

    private String bloodGroup;

    private String dateOfJoin;

    private String profileBase64;

    private String designation;

    private PanCardInput panCardInput;

    private AadharInput aadharInput;

    private BankPassbookInput bankPassbookInput;

    private PoliceVerificationInput policeVerificationInput;
}
