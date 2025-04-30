package com.efuel.model;

import java.time.LocalDateTime;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;

import jakarta.persistence.*;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Entity
@Table(name = "central_notification_details")
public class CentralNotificationDetails {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "notification_type", nullable = false)
	private String notificationType;

	@Column(name = "notification_title", nullable = false)
	private String notificationTitle;

	@Column(name = "notification_description", columnDefinition = "TEXT")
	private String notificationDescription;

	@Column(name = "sender_id")
	private Integer senderId;

	@Column(name = "receiver_id")
	private String receiverId;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	@Column(name = "created_time", updatable = false)
	private LocalDateTime createdTime;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	@Column(name = "updated_time")
	private LocalDateTime updatedTime;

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
