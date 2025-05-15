package com.efuel.model;

import jakarta.persistence.*;
import lombok.Data;

import com.efuel.util.EfuelUtil;

import java.time.LocalDateTime;

@Entity
@Table(name = "tank")
@Data
public class PetrolPumpTankdetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "fuel_type")
    private String fuelType;

    @Column(name = "tank_number")
    private String tankNumber;

    @Column(name = "tank_capacity")
    private Double tankCapacity;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "available_fuel")
    private Double availableFuel;

    @Column(name = "created_time")
    private LocalDateTime createdTime;

    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @PrePersist
    protected void onCreate() {
        createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }
}