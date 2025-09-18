package com.efuel.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonInclude;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.apache.poi.util.Internal;
import org.hibernate.annotations.BatchSize;
import org.springframework.boot.autoconfigure.batch.BatchDataSource;

import java.time.LocalDateTime;
import java.util.Date;

@Entity
@Table(name = "credits")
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

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "recipient_name")
    private String recipientName;

    @Column(name = "assigned_to_user_id")
    private Integer assignedToUserId;

    @Column(name = "is_approved_request")
    private Boolean isApprovedRequest;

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

//    @Column(name = "vehicles_id")
//    private Integer vehiclesId;

    @Column(name = "driver_photo")
    private String driverPhoto;

    @Column(name = "receipt_photo")
    private String receiptPhoto;

    @Column(name = "created_date")
    @Temporal(TemporalType.TIMESTAMP)
    private LocalDateTime createdDate;

    @Column(name = "approved_date")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH-mm")
    @Temporal(TemporalType.TIMESTAMP)
    private LocalDateTime approvedDate;

    @Column(name = "completed_date")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH-mm")
    private LocalDateTime completedDate;


    @Column(name = "remarks")
    @Basic(optional = true)
    private String remarks;


    @Column(name = "given_remarks")
    @Basic(optional = true)
    private String givenRemarks;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id",nullable = false)
    @BatchSize(size = 1000)
    private Customer customer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "vehicles_id", referencedColumnName = "id")
    @BatchSize(size = 1000)
    private VehicleDetails vehicleDetails;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "products_id", referencedColumnName = "id")
    @BatchSize(size = 1000)
    private ProductDetails productDetails;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "users_detail_id")
    @BatchSize(size = 1000)
    private User user;

}
