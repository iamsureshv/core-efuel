package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "subscription_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class SubscriptionDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "status")
    private String status;

    @Column(name = "subscription_start_date")
    private String subscriptionStartDate;

    @Column(name = "subscription_end_date")
    private String subscriptionEndDate;

    @Column(name = "subscription_type")
    private String subscriptionType;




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
