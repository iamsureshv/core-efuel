package com.efuel.response;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
public class AuthResponse {
	private String token;
	private Integer userId;
	private String message;
	private String email;
	private String name;
	private Integer petrolpumpId;
	private String profilePicture;
//	private 
	private String role;
    private Boolean isSubscribed;
	private Boolean isFirstTimeLogin;
}
