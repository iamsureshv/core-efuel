package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import jdk.jfr.Enabled;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "fuel_stock_log")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelStockLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "current_stock")
    private Double currentStock;
    @Column(name = "opening_stock")
    private Double openingStock;
    @Column(name = "closing_stock")
    private Double closingStock;
    @Column(name = "fuel_stock_id")
    private Integer fuelStockId;

    @Column(name = "created_time", updatable = false)
    private String createdTime;

    @Column(name = "updated_time")
    private String updatedTime;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "fuel_stock_id", insertable = false, nullable = false, updatable = false, referencedColumnName = "id")
    private FuelStock fuelStock;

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
