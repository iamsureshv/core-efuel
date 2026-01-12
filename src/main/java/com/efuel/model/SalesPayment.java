package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "sales_payment")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
@ToString
public class SalesPayment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "amount")
    private Double amount;

    @Column(name = "upi")
    private String upi;

    @Column(name = "payment_type")
    private String paymentType;

    @Column(name = "payment_image")
    private String paymentImage;


    @Column(name = "carry_forward")
    private Double carryForward;

    @Column(name = "utr_no")
    private  String utrNo;

    @Column(name = "transaction_number")
    private String transactionNumber;


    @Column(name = "sales_calculation_id")
    private Integer salesCalculationId;

    @Column(name = "status")
    private String status;


    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;


    @Column(name = "date")
    private String date;

    @Column(name = "created_time", updatable = false)
    private String createdTime;

    @Column(name = "updated_time")
    private String updatedTime;

    @PrePersist
    protected void onCreate() {
        this.createdTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();

    }


}
