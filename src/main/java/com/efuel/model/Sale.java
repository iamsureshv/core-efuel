package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "sale")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Sale  {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "user_id")
    private Integer userId;

    @Column(name = "fuel_sale_id")
    private Integer fuelSaleId;

    @Column(name = "non_fuel_Sale_id")
    private Integer nonFuelSaleId;

    @Column(name = "credit_id")
    private Integer creditId;

    @Column(name = "sale_date")
    private String saleDate;

    @Column(name = "expense_id")
    private Integer expenseId;

    @Column(name = "payment_id")
    private Integer paymentId;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "testing_quantity")
    private Integer testingQuantity;

    @Column(name = "yesterday_sales")
    private Double yesterdaySales;

    @Column(name = "todays_sales")
    private Double todaysSales;

    @Column(name = "cumulative_sales")
    private Double cumulativeSales;

    @Column(name = "sale_date")
    private String saleDate;
  
    @Column(name = "fuel_type")
    private String fuelType;

    @Column(name = "daily_sales_report")
    private String dailySalesReport;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "created_time", updatable = false)
    private LocalDateTime createdTime;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @PrePersist
    protected void onCreate() {
        this.createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }
    @PreUpdate
    protected void onUpdate() {
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }


    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", insertable = false, updatable = false)
    @JsonIgnore
    private User user;
}


