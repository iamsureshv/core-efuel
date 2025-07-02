package com.efuel.model;

import java.time.LocalDateTime;

import com.efuel.util.EfuelUtil;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@Entity
@Table(name = "post_decantation_check")
public class PostDecantationCheck {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "observed_density")
	private String observedDensity;

	@Column(name = "observed_tempreture") // You can change to "temperature" if needed
	private String observedTempreture;

	@Column(name = "density_at_15_deg_cel")
	private String densityAt15DegCel;

	@Column(name = "density_details_id")
	private Integer densityDetailsId;

	@Column(name = "created_time")
	private LocalDateTime createdTime;

	@Column(name = "updated_time")
	private LocalDateTime updatedTime;

	@OneToOne
	@JoinColumn(name = "density_details_id", referencedColumnName = "id" , insertable = false, updatable = false)
	private DensityDetails densityDetails;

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
