package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
public class LoginRequestForUser {
	private String login_ad_id;
	private String password;
}
