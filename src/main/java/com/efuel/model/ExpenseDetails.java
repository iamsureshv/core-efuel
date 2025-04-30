package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "expense_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ExpenseDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "expense_type")
    private String expenseType;

    @Column(name = "volume")
    private Double volume;

    @Column(name = "total_amount")
    private Double totalAmount;

    @Column(name = "dg_fuel_receipt")
    private String dgFuelReceipt;

    @Column(name = "dg_fuel_video")
    private String dgFuelVideo;

    @Column(name = "title")
    private String title;

    @Column(name = "bill_image")
    private String billImage;

    @Column(name = "description")
    private String description;

    @Column(name = "expense_date")
    private String expenseDate;

    @Column(name = "user_id")
    private Integer userId;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "status")
    private String status;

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

