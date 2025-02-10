package com.efuel.model;

import java.util.Date;
import org.hibernate.annotations.BatchSize;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "users")
@Setter
@Getter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
public class User extends BaseModel {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "email_id")
	private String emailId;

	@Column(name = "full_name")
	private String fullName;

	@Column(name = "mobile")
	private String mobile;

	@Column(name = "address")
	private String address;

	@Column(name = "profile_picture")
	private String profilePicture;

	@Column(name = "gender")
	private String gender;

	@Column(name = "status")
	private String status;

	@Enumerated(EnumType.STRING)
	@Column(name = "role")
	private Roles role;

}
