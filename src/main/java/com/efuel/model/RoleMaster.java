package com.efuel.model;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;


import jakarta.persistence.*;
import org.hibernate.annotations.BatchSize;
import org.hibernate.annotations.Fetch;
import org.hibernate.annotations.FetchMode;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.Set;

@Entity
@Table(name = "role_master")
@Setter
@Getter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
public class RoleMaster extends BaseModel {

	/**
	 * serialVersionUID
	 */
	private static final long serialVersionUID = 1L;
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "id", updatable = false, nullable = false)
	private Integer id;

	@Column(name = "role_id", updatable = false, nullable = false)
	private Integer roleId;

	@Column(name = "user_id", updatable = false, nullable = false)
	private Integer userId;

	@OneToMany(cascade = CascadeType.ALL, fetch = FetchType.LAZY)
	@Fetch(FetchMode.JOIN)
	@BatchSize(size = 1000)
	@JoinColumn(name = "id", referencedColumnName = "role_id", insertable = false, updatable = false)
	private Set<Role> roles;

	@Fetch(FetchMode.SELECT)
	@BatchSize(size = 1000)
	@JsonProperty("user")
	@ManyToOne(cascade = CascadeType.ALL, fetch = FetchType.LAZY)
	@JoinColumn(name = "user_id", referencedColumnName = "id", nullable = false, insertable = false, updatable = false)
	private User user;

}
