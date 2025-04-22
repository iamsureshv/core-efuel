package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "nozzle")
@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
public class Nozzle {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "nozzle_number")
    private Integer nozzleNumber;
    @Column(name = "fuel_type")
    private String fuelType;
    @Column(name = "dispensing_unit_id")
    private Integer dispensingUnitId;
//    @Column(name = "opening_nozzle")
//    private Double openingNozzle;
//    @Column(name = "closing_nozzle")
//    private Double closingNozzle;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "created_time", updatable = false)
    private LocalDateTime createdTime;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonIgnore
    @JoinColumn(name = "dispensing_unit_id", insertable = false, nullable = false, updatable = false, referencedColumnName = "id")
    private DispensingUnit dispensingUnit;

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
