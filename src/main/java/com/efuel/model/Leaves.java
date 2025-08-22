package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;
import java.util.Date;

@Entity
@Table(name = "leaves")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
public class Leaves {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;
	@Column(name = "leave_type")
	private String leaveType;
	@Column(name = "start_time")
	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	private LocalDateTime startTime;
	@Column(name = "end_time")
	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	private LocalDateTime endTime;
	@Column(name = "active", nullable = false, columnDefinition = "boolean default true")
	private boolean active = true;
	@Column(name = "purpose")
	private String purpose;
	@Column(name = "status")
	private String status;
	@Column(name = "petrol_pump_id")
	private Integer petrolPumpId;
	@ManyToOne
	@JoinColumn(name = "user_id")
    @BatchSize(size = 1000)
    private User user;
	@Column(name = "remarks")
	private String remarks;
	@Column(name = "created_date", nullable = false)
	@Temporal(TemporalType.TIMESTAMP)
	private Date createdDate;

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
