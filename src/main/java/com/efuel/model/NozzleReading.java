package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "nozzle_reading")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@Builder
public class NozzleReading {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;


    @Column(name = "nozzle_id")
    private Integer nozzleId;
    @Column(name = "opening_reading")
    private Double openingReading;
    @Column(name = "closing_reading")
    private Double closingReading;
    @Column(name = "date")
    private String date;
    @Column(name = "nozzle_id")
    private Integer nozzleId;

    @Column(name = "opening_reading")
    private Double openingReading;

    @Column(name = "closing_reading")
    private Double closingReading;

    @Column(name = "date")
    private String date;

    @Column(name = "sale_amount")
    private Double saleAmount;
    @Column(name = "sale_volume")
    private Double saleVolume;

    @Column(name = "fuel_Sale_id")
    private Integer fuelSaleId;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "created_time", updatable = false)
    private LocalDateTime createdTime;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @ManyToOne
    @JoinColumn(name = "nozzle_id", insertable = false, nullable = false, updatable = false, referencedColumnName = "id")
    private Nozzle nozzle;

    @PrePersist
    protected void onCreate() {
        this.createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @PreUpdate
    protected void onUpdate() {

        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @ManyToOne
    @JoinColumn(name = "nozzle_id", insertable = false, nullable = false, updatable = false, referencedColumnName = "id")
    private Nozzle nozzle;

}
