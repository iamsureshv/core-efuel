package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "notification_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NotificationDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "title")
    private String title;

    @Column(name = "subject")
    private String subject;

    @Column(name = "notification_type")
    private String notificationType;

    @Column(name = "status")
    private String status;

    @Column(name = "created_time", updatable = false)
    private String createdTime;

    @Column(name = "updated_time")
    private String updatedTime;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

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
