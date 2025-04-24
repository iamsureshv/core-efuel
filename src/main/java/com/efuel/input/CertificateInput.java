package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CertificateInput {

    private Integer id;
    private Integer petrolPumpId;
    private String certificateName;
    private String expireDate;
}
