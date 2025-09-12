package com.efuel.model;

import com.efuel.util.EfuelUtil;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonManagedReference;

import jakarta.persistence.*;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "users_detail")
@Setter
@Getter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
@Builder
public class User {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "email_id")
	private String emailId;

	@Column(name = "full_name")
	private String fullName;

	@Column(name = "user_name")
	private String userName;

	@Column(name = "mobile")
	private String mobile;

	@Column(name = "secondary_contact")
	private String secondaryContact;

	@Column(name = "company_name")
	private String companyName;

	@Column(name = "address")
	private String address;

	@Column(name = "is_initial_set_up")
	private Boolean isInitialSetUp = false;

	@Column(name = "profile_picture")
	private String profilePicture;

	@Column(name = "gender")
	private String gender;

	@Column(name = "is_login")
	private Boolean isLogin;

	@Column(name = "first_time_login")
	private Boolean firstTimeLogin = true;

	@Column(name = "device_id", nullable = true)
	private String deviceId;

	@Column(name = "status")
	private String status;

	@Column(name = "password")
	@Size(min = 5, max = 18, message = "Password must be between 5 and 18 characters")
	private String password;

	@Column(name = "is_subscribed")
	private Boolean isSubscribed = true;

	@Column(name = "designation")
	private String designation;

	@Column(name = "blood_group")
	private String bloodGroup;

	@Column(name = "date_of_joining")
	private String dateOfJoining;

	@Column(name = "pan_card_no")
	private String panCardNo;

	@Column(name = "pan_card_doc")
	private String panCardDoc;

	@Column(name = "aadhar_card_no")
	private String aadharCardNo;

	@Column(name = "aadhar_card_doc")
	private String aadharCardDoc;

	@Column(name = "bank_passbook")
	private String bankPassbook;

	@Column(name = "police_verification_doc")
	private String policeVerificationDoc;

	@ManyToOne
	@JoinColumn(name = "role_id")
    @BatchSize(size = 1000)
    private Role role;

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    @BatchSize(size = 1000)
    private List<Shift> shifts;

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    @BatchSize(size = 1000)
    private List<Leaves> leaves;

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
	@JsonManagedReference
    @BatchSize(size = 1000)
    private List<AttendanceDetails> attendanceDetails;

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    @BatchSize(size = 1000)
    private List<CreditDetails> creditDetails;

	@OneToMany(mappedBy = "user")
	@JsonIgnore
    @BatchSize(size = 1000)
    private List<Sale> sales;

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

	public User(Integer userId) {
	}
}
