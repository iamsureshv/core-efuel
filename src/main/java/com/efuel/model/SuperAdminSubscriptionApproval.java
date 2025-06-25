package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "super_admin_subscription_approval")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class SuperAdminSubscriptionApproval {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;
    @Column(name = "petrol_pump_name")
    private String petrolPumpName;
    @Column(name = "status")
    private String status;
    @Column(name = "subscription_start_date")
    private String subscriptionStartDate;
    @Column(name = "subscription_end_date")
    private String subscriptionEndDate;
    @Column(name = "subscription_type")
    private String subscriptionType;
    @Column(name = "approved_by")
    private String approvedBy;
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
