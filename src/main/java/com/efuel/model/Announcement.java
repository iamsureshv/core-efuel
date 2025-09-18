package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "announcement")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@Builder
public class Announcement {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "description",columnDefinition = "TEXT")
    private String description;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "created_time")
    private LocalDateTime createdTime;

    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @Column(name = "user_id")
    private Integer userId;

    @PrePersist
    protected void onCreate() {
        createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }
}
