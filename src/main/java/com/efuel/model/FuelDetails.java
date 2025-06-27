//package com.efuel.model;
//
//import java.time.LocalDateTime;
//
//import com.efuel.util.EfuelUtil;
//
//import jakarta.persistence.*;
//import lombok.AllArgsConstructor;
//import lombok.Getter;
//import lombok.NoArgsConstructor;
//import lombok.Setter;
//
//@Entity
//@Table(name = "fuel_details")
//@AllArgsConstructor
//@NoArgsConstructor
//@Getter
//@Setter
//public class FuelDetails {
//
//	@Id
//	@GeneratedValue(strategy = GenerationType.IDENTITY)
//	private Integer id;
//
//	@Column(name = "fuel_type", nullable = false)
//	private String fuelType;
//
//	@Column(name = "quantity", nullable = false)
//	private String quantity;
//
//	@Column(name = "price", nullable = false)
//	private String price;
//
//	@Column(name = "created_time")
//	private LocalDateTime createdTime;
//
//	@Column(name = "updated_time")
//	private LocalDateTime updatedTime;
//
//	@PrePersist
//	protected void onCreate() {
//		createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
//		updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
//	}
//
//	@PreUpdate
//	protected void onUpdate() {
//		updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
//	}
//}
