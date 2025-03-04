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
    private String vehicleNumber;

    @Enumerated(EnumType.STRING)
    @Column(name = "credit_request_type")
    private CreditRequestType creditRequestType;

    @Column(name = "created_by")
    private String createdBy;

    @Column(name = "approved_by")
    private String approvedBy;

    @Column(name = "status")
    private String status;

    @Column(name = "approved_quantity")
    private Double approvedQuantity;

    @Column(name = "remarks")
    @Basic(optional = true)
    private String remarks;

    @ManyToOne
    @JoinColumn(name = "customer_id",nullable = false)
    private Customer customer;

    @ManyToOne
    @JoinColumn(name = "vehicle_details_id")
    private VehicleDetails vehicleDetails;

    @ManyToOne
    @JoinColumn(name = "product_detail_id", referencedColumnName = "id")
    private ProductDetails productDetails;

    @ManyToOne
    @JoinColumn(name = "users_detail_id")
    private User user;

}
