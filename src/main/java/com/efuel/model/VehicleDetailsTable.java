package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "vehicle_details_table")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class VehicleDetailsTable {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;


    @Column(name = "fuel_type")
    private String fuelType;


    @Column(name = "vehicle_type")
    private String vehicleType;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "tank_capacity")
    private Double tankCapacity;

    @Column(name = "vehicle_number")
    private String vehicleNumber;

    @Column(name = "customer_id")
    private Integer customerId;

    @Column(name = "status")
    private String status;

    @Column(name = "created_time")
    private String createdTime;
    @Column(name = "updated_time")
    private String updatedTime;


    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(referencedColumnName = "id", updatable = false, nullable = false, insertable = false)
    @JsonIgnore
    @BatchSize(size = 1000)
    private Customer customer;

    @PrePersist
    protected void onCreate() {
        createdTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
    }

}
