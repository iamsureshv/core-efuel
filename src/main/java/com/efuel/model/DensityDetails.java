package com.efuel.model;

import java.time.LocalDateTime;

import com.efuel.util.EfuelUtil;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "density_details")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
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

    @BatchSize(size = 1000)
    @OneToOne(fetch = FetchType.LAZY)
//	@OneToOne(fetch = FetchType.LAZY, mappedBy = "densityDetails", cascade = CascadeType.ALL)
    @JoinColumn(name = "id", referencedColumnName = "density_details_id" , insertable = false, updatable = false)
	private PreDecantationDensityCheck preDecantationDensityCheck;

    @BatchSize(size = 1000)
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "id", referencedColumnName = "density_details_id" , insertable = false, updatable = false)
//    @OneToOne(fetch = FetchType.LAZY, mappedBy = "densityDetails", cascade = CascadeType.ALL)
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
