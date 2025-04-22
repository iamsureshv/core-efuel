package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.PreUpdate;
import org.hibernate.annotations.UpdateTimestamp;
import com.fasterxml.jackson.annotation.JsonIgnore;

import jakarta.persistence.Column;
import jakarta.persistence.MappedSuperclass;
import jakarta.persistence.PrePersist;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.io.Serializable;
import java.time.LocalDateTime;

@MappedSuperclass
@Setter
@Getter
@AllArgsConstructor
@NoArgsConstructor
public abstract class BaseModel implements Serializable {

	/**
	 * serialVersionUID
	 */
	private static final long serialVersionUID = 1L;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	@Column(name = "created_time", updatable = false)
	private LocalDateTime createdTime;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	@Column(name = "updated_time")
	private LocalDateTime updatedTime;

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