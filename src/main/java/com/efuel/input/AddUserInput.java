package com.efuel.input;
import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AddUserInput {
    private String fullName;
    private String emailId;
    private String mobilNo;
    private String role;
    private String companyName;
    private Integer petrolPumpId;
}

