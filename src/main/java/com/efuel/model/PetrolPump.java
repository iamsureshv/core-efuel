package com.efuel.model;

import java.time.LocalDateTime;

import com.efuel.util.EfuelUtil;


import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;

@Entity
@Table(name = "petrol_pump")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
@BatchSize(size = 1000)
public class PetrolPump {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "petrol_pump_name")
	private String petrolPumpName;

	@Column(name = "omc")
	private String OMC;

	@Column(name = "address")
	private String address;

	@Column(name = "state")
	private String state;

	@Column(name = "city")
	private String city;

	@Column(name = "latitude")
	private Double latitude;

	@Column(name = "longitude")
	private Double longitude;

	@Column(name = "zip_code")
	private String zipCode;

	@Column(name = "company_email")
	private String companyEmail;

	@Column(name = "mobile")
	private String mobile;

	@Column(name = "notification_type")
	private String notificationType;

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

