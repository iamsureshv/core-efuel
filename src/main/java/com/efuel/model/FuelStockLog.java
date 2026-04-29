package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "fuel_stock_log")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
@BatchSize(size = 1000)
@ToString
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

    @Column(name = "receipt")
    private Double receipt;

    @Column(name = "sale_id")
    private Integer saleId;

    @Column(name = "tank_number")
    private Integer tankNumber;

    @Column(name = "fuel_stock_id")
    private Integer fuelStockId;

    @Column(name = "date")
    private String date;

    @Column(name = "created_time", updatable = false)
    private String createdTime;

    @Column(name = "updated_time")
    private String updatedTime;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "fuel_stock_id", insertable = false, nullable = false, updatable = false, referencedColumnName = "id")
    @BatchSize(size = 1000)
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
