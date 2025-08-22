package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;

@Entity
@Table(name = "purchase_fuel_type")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PurchaseFuelType {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "fuel_type")
    private String  fuelType;

    @Column(name = "litres")
    private Double litres;

    @Column(name = "base_value")
    private Double baseValue;

    @Column(name = "vat")
    private Double vat;

    @Column(name = "tcs")
    private Double  tcs;

    @Column(name = "amount")
    private Double amount;

    @ManyToOne
    @JoinColumn(name = "purchase_id")
    @BatchSize(size = 1000)
    private PurchaseDetails purchaseDetails;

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



}
