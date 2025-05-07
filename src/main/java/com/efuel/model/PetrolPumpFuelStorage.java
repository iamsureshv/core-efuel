package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "petrol_pump_fuel_storage")
@NoArgsConstructor
@AllArgsConstructor
@Getter
@Setter
public class PetrolPumpFuelStorage {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private  Integer id;

    @Column(name = "fuel_type")
    private String fuelType;

    @Column(name = "tank_no")
    private  Integer tankNo;

    @Column(name = "tank_capacity")
    private  Integer tankCapacity;

    @Column(name = "available_fuel")
    private  Integer  availableFuel;

}
