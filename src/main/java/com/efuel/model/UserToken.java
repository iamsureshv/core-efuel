package com.efuel.model;

import org.hibernate.annotations.BatchSize;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "user_token")
@Setter
@Getter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
public class UserToken {
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "user_id")
	private Integer userId;

	@Column(name = "token")
	private String token;

	@Column(name = "created_time")
	private String createdTime;

	@Column(name = "status")
	private String status;
}
