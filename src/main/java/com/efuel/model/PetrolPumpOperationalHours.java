package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "petrol_pump_operational_hours")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PetrolPumpOperationalHours {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "shift1_start")
    private String shift1Start;

    @Column(name = "shift1_end")
    private String shift1End;

    @Column(name = "shift2_start")
    private String shift2Start;

    @Column(name = "shift2_end")
    private String shift2End;

    @Column(name = "shift3_start")
    private String shift3Start;

    @Column(name = "shift3_end")
    private String shift3End;

    @Column(name = "petrolPumpId")
    private Integer petrolPumpId;


}
