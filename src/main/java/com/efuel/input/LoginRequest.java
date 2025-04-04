package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
public class LoginRequest {
	private String email;
	private String password;
	private String empId;
	private String userName;
	private String userType;
}
