package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "custom_audit_report_type")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
@ToString
public class CustomAuditReportType {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "report_name")
    private String reportName;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

}
