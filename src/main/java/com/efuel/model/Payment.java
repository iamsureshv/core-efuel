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

    @Column(name = "transaction_number")
    private String transactionNumber;

    @Column(name = "date")
    private String date;

    @Column(name = "remark")
    private String remark;

    @Column(name = "status")
    private String status;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "user_id")
    private Integer userId;

    @Column(name = "credit_customer_id")
    private Integer creditCustomerId;

}
