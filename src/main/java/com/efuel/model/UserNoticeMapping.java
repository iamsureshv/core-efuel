package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "user_notice_mapping")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 50)
public class UserNoticeMapping {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "receiver_id")
    private Integer receiverId;

    @Column(name = "sender_id")
    private Integer senderId;

    @Column(name = "is_read")
    private Boolean isRead;

    @Column(name = "notification_id")
    private Integer notificationId;

    @Column(name = "updated_time")
    private String updatedTime;

    @Column(name = "created_time", updatable = false)
    private String createdTime;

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
