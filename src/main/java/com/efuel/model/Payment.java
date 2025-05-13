package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "payment")
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class Payment {


    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "payment_type")
    private String paymentType;

    @Column(name = "amount")
    private Double amount;

    @Column(name = "upi")
    private String upi;

    @Column(name = "payment_image")
    private String paymentImage;

    @Column(name = "payment_screenshot")
    private String paymentScreenshot;

    @Column(name = "carry_forward")
    private Double carryForward;

    @Column(name = "utr_no")
    private  Double utrNo;

    @Column(name = "transaction_number")
    private String transactionNumber;

    @Column(name = "date")
    private String date;

    @Column(name = "remark")
    private String remark;

    @Column(name = "sales_calculation_id")
    private Integer salesCalculationId;

    @Column(name = "status")
    private String status;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "user_id")
    private Integer userId;

    @Column(name = "credit_customer_id")
    private Integer creditCustomerId;

}
