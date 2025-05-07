package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "petrol_pump_fuel_price")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PetrolPumpFuelPrice {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "fuel_type")
    private String fuelType;

    @Column(name = "price")
    private Double price;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;
}
