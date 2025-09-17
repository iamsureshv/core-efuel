package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Date;

import com.efuel.util.EfuelUtil;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "advanced_salary")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AdvanceSalary {
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "requested_date")
	private LocalDate date;

	@Column(name = "purpose")
	private String purpose;

	@Column(name = "petrol_pump_id")
	private Integer petrolPumpId;

	@Column(name = "approved_amount")
	private Double approvedAmount;

	@Column(name = "requested_amount", nullable = true)
	private Double requestedAmount;

	@ManyToOne
	@JoinColumn(name = "user_id", nullable = false)
    @BatchSize(size = 1000)
    private User user;

	@Column(name = "status")
	private String status;

	@Column(name = "remarks")
	private String remarks;

    @Column(name = "is_active")
    private Boolean isActive;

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
