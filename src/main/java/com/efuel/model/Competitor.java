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
    @Column(name = "created_time")
    private LocalDateTime createdTime;
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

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
