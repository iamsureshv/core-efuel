package com.efuel.model;
import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "dip")
@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
@BatchSize(size = 1000)
public class Dip {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "dip")
    private Double dip;

    @Column(name = "water_dip")
    private Double waterDip;
    @Column(name = "tank_id")
    private Integer tankId;

    @Column(name = "tank_number")
    private Integer tankNumber;

    @Column(name = "sale_id")
    private Integer saleId;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "created_time", updatable = false)
    private LocalDateTime createdTime;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @OneToMany(cascade = CascadeType.ALL)
    private List<DipLog> dipLogs;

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
