package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "competitor")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@Builder
public class Competitor {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "competitor_name")
    private String competitorName;
    @Column(name = "month")
    private String month;
    @Column(name = "fuel")
    private String fuel;
    @Column(name = "total_purchase_volume")
    private String totalPurchaseVolume;
    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;
    @Column(name = "date")
    private String date;
    @Column(name = "created_time")
    private String createdTime;
    @Column(name = "updated_time")
    private String updatedTime;

    @PrePersist
    protected void onCreate() {
        createdTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString();
    }

}
