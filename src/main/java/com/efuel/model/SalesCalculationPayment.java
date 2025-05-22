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
//@Getter
//@Setter
//@AllArgsConstructor
//@NoArgsConstructor
//@Entity
//@Table(name = "sales_calculation_payment")
//public class SalesCalculationPayment {
//
//	@Id
//	@GeneratedValue(strategy = GenerationType.IDENTITY)
//	private Integer id;
//
//	@Column(name = "payment_type", nullable = false)
//	private String paymentType;
//
//	@Column(nullable = false)
//	private Double amount;
//
//	@Column(name = "store_date", nullable = false)
//	private String storeDate;
//
//	@Column(name = "image_path")
//	private String imagePath;
//
//	@Column(nullable = false)
//	private Integer petrolPumpId;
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
