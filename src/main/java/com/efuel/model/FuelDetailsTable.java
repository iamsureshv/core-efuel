package com.efuel.model;

import java.time.LocalDateTime;

import com.efuel.util.EfuelUtil;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "fuel_details_table")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
public class FuelDetailsTable {
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;
	@Column(name = "fuel_type")
	private String fuelType;

	@Column(name = "quantity")
	private String quantity;

	@Column(name = "petrol_pump_id")
	private Integer petrolPumpId;

	@Column(name = "price")
	private Double price;

	@Column(name = "created_time")
	private LocalDateTime createdTime;

	@Column(name = "updated_time")
	private LocalDateTime updatedTime;

	@Column(name = "fuel_category_id")
	private Integer fuelCategoryId;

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
