package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "credit_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "credit_amount")
    private Double creditAmount;

    @Column(name = "driver_name")
    private String driverName;

    @Column(name = "vehicle_number")
    private Integer vehicleNumber;

    @Enumerated(EnumType.STRING)
    @Column(name = "credit_request_type")
    private CreditRequestType creditRequestType;

    @Column(name = "status")
    private String status;

    @Column(name = "reason")
    @Basic(optional = true)
    private String reason;

    @Enumerated(EnumType.STRING)
    @Column(name = "fill_type")
    private FillType fillType;

}
