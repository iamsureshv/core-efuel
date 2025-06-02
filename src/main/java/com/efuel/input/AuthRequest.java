package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AuthRequest {
	private String emailOrMobile;
	private String password;
	private String deviceId;
}
