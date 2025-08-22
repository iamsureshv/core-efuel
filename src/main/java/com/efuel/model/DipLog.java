package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;

@Entity
@Table(name = "dip_log")
@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
@BatchSize(size = 1000)
public class DipLog {


    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "dip_id")
    private Integer dipId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "dip_id", insertable = false, nullable = false, updatable = false, referencedColumnName = "id")
    private Dip dipDetails;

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
