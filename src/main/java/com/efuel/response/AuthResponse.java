package com.efuel.response;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
public class AuthResponse {
	private String token;
	private String message;
	private String email;
	private String name;
	private String id;
	private String empId;
	private List<String> roles;
}
