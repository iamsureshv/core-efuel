package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "petrol_pump_dropdown")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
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
