package com.efuel.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonInclude;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "vehicles")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class VehicleDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;


    @Column(name = "fuel_type")
    private FuelType fuelType;

    @Column(name = "fill_type")
    private String fillType;

    @Column(name = "requested_litres")
    private Double requestedLitres;

    @Column(name = "driver_photo")
    private String driverPhoto;

    @Column(name = "receipt_photo")
    private String receiptPhoto;

    @Column(name = "approved_litres")
    private Double approvedLitres;

    @Column(name = "given_litres")
    private Double givenLitres;

    @Column(name = "amount")
    private Double amount;

    @Column(name = "vehicle_type")
    private String vehicleType;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "tank_capacity")
    private Double tankCapacity;

    @Column(name = "vehicle_number")
    private String vehicleNumber;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    @JsonIgnore
    private Customer customer;
}
