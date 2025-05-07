package com.efuel.input;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AuditInput {

    private Integer id;
    private String date;
    private String auditDocName;
    private String auditRemark;
    private Integer petrolPumpId;
    private String auditReportType;
}
