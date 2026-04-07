package com.efuel.response;

import java.util.List;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Setter
@Getter
@AllArgsConstructor
@NoArgsConstructor
public class AuthResponse {
	private String token;
	private Integer userId;
	private String message;
	private String email;
	private String name;
    private String petrolpumpName;
	private Integer petrolpumpId;
	private String profilePicture;
	private String subscriptionEndDate;
//	private 
	private String role;
    private Integer roleId;
    private Boolean isSubscribed;
	private Boolean isFirstTimeLogin;
	private String mobileNumber;
	private String alreadyLoggedInDeviceId;
	private Boolean anotherDeviceLoggedIn;
    private Boolean isInitialSetupComplete;
//	private Boolean isClosingBalanceExist;
}
