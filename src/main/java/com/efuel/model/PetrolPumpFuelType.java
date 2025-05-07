package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "petrol_pump_fuel_type")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PetrolPumpFuelType {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private  Integer id;

    @Column(name = "fuel_type")
    private String fuelType;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

}
