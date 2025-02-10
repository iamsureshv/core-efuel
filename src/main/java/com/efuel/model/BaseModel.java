package com.efuel.model;

import org.hibernate.annotations.UpdateTimestamp;
import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonIgnore;

import jakarta.persistence.Column;
import jakarta.persistence.MappedSuperclass;
import jakarta.persistence.PrePersist;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.io.Serializable;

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

	@JsonIgnore
	@Column(name = "created_date")
	private String createdDate;

	@JsonIgnore
	@UpdateTimestamp
	@Column(name = "modified_date", columnDefinition = "TIMESTAMP DEFAULT CURRENT_TIMESTAMP")
	private String modifiedDate;

	@PrePersist
	protected void onCreate() {
		this.createdDate = EfuelUtil.changeCurrentTimeToDateFromGmtToIST();
	}

}