package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "cso_report")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CSOReport {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "from_date")
    private String fromDate;

    @Column(name = "to_date")
    private String toDate;

    @Column(name = "opening_stock")
    private Double openingStock;

    @Column(name = "sales")
    private Double sales;

    @Column(name = "receipt")
    private Double receipt;

    @Column(name = "serial_no")
    private String serialNo;

    @Column(name = "fuel_type")
    private  String fuelType;

    @Column(name = "shortage")
    private Double shortage;

    @Column(name = "total")
    private Double total;

    @Column(name = "balance")
    private Double balance;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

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
