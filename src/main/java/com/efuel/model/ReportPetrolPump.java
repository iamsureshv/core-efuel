package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.checkerframework.checker.units.qual.C;

@Entity
@Table(name = "report_petrol_pump")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
public class ReportPetrolPump {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "petrol_pump_id")
    private  Integer petrolPumpId;

    @Column(name = "report_id")
    private Integer reportId;

}
