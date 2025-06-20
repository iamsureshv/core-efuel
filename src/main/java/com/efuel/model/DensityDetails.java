package com.efuel.model;

import java.time.LocalDateTime;

import com.efuel.util.EfuelUtil;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "density_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DensityDetails {
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "store_date")
	private String storeDate;

	@Column(name = "fuel_type")
	private String fuelType;

	@Column(name = "remark")
	private String remark;

	@Column(name = "image", columnDefinition = "TEXT")
	private String image;

	@Column(name = "petrolpump_id")
	private Integer petrolPumpId;

	@Column(name = "user_id")
	private Integer userId;

	@Column(name = "created_time")
	private LocalDateTime createdTime;

	@Column(name = "updated_time")
	private LocalDateTime updatedTime;

	@OneToOne(fetch = FetchType.LAZY, mappedBy = "densityDetails", cascade = CascadeType.ALL)
	private PreDecantationDensityCheck preDecantationDensityCheck;

	@OneToOne(fetch = FetchType.LAZY, mappedBy = "densityDetails", cascade = CascadeType.ALL)
	private PostDecantationCheck postDecantationCheck;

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
