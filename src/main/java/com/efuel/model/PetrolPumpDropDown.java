package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "petrol_pump_dropdown")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class PetrolPumpDropDown {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY )
    private Integer id;

    @Column(name = "key")
    private String key;

    @Column(name = "value")
    private String value;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;



}
