package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "vehicle_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class VehicleDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "driver_name")
    private String driverName;

    @Column(name = "vehicle_number")
    private Integer vehicleNumber;

    @Column(name = "fuel_type")
    private String fuelType;

    @Column(name = "fill_type")
    private String fillType;

    @Column(name = "requested_litres")
    private Double requestedLitres;

    @Column(name = "driver_photo")
    private String driverPhoto;

    @Column(name = "approved_litres")
    private Double approvedLitres;

    @Column(name = "amount")
    private Double amount;
}
