package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "profit_and_loss")
@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
public class ProfitLoss {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "fuel_type")
    private String fuelType;
    @Column(name = "sales_volume")
    private Double salesVolume;
    @Column(name = "stock_volume")
    private Double stockVolume;
    @Column(name = "sales_margin")
    private Double salesMargin;
    @Column(name = "dealer_margin")
    private Double dealerMargin;
    @Column(name = "expense")
    private Double expense;
    @Column(name = "profit_and_loss")
    private Double profitAndLoss;
    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;
    @Column(name = "submit_date")
    private String submitDate;
    @Column(name = "month_year")
    private String monthYear;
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
