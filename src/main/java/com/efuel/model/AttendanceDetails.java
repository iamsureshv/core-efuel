package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonBackReference;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;

@Entity
@Table(name = "attendance_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AttendanceDetails {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	private String status;

	@JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
	private LocalDateTime startDate;

	@JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
	private LocalDateTime endDate;

	@Column(name = "attendance_date")
	private String date;

	@ManyToOne
	@JoinColumn(name = "user_id", nullable = false)
	@JsonBackReference
    @BatchSize(size = 1000)
    private User user;

	@ManyToOne
	@JoinColumn(name = "leave_id", nullable = true)
    @BatchSize(size = 1000)
    private Leaves leave;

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
