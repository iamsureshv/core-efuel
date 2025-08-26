package com.efuel.model;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

import com.efuel.util.EfuelUtil;
import lombok.ToString;

@Entity
@Table(name = "sales_calculations")
@Data
@NoArgsConstructor
@ToString
public class SaleCalculation {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "stored_date", nullable = false)
	private String storedDate;

	@Column(name = "manager_id", nullable = false)
	private Integer managerId;

	@Column(name = "created_time", nullable = false)
	private LocalDateTime createdTime;

	@Column(name = "update_time")
	private LocalDateTime updatedTime;

	@Column(name = "petrolpump_id")
	private Integer petrolPumpId;

	@Column(name = "opening_balance")
	private Double openingBalance;

	@Column(name = "closing_balance")
	private Double closingBalance;

	@Column(name = "remarks")
	private String remarks;

	@Column(name = "status")
	private String status;

	@Column(name = "approved_by_id")
	private Integer approvedById;

	@Column(name = "is_active")
	private String isActive;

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
