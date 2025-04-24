package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;

import java.util.List;

@Entity
@Table(name = "certificate")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class Certificate {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "certificate_name")
    private String certificateName;
    @Column(name = "expire_date")
    private String expireDate;

    @Column(name = "certificate_pdf")
    private String certificatePdf;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

}
