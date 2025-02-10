//package com.efuel.serviceimpl;
//
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.beans.factory.annotation.Value;
//import org.springframework.stereotype.Service;
//
//import com.efuel.input.LoginRequest;
//import com.efuel.input.LoginRequestForUser;
//import com.efuel.model.User;
//import com.efuel.response.AuthResponse;
//import com.efuel.response.LoginDetails;
//import com.efuel.security.JwtService;
//import com.efuel.service.AuthService;
//import lombok.extern.slf4j.Slf4j;
//
//@Service
//@Slf4j
//public class AuthServiceImpl implements AuthService {
//
//	@Autowired
//	private JwtService jwtService;
//
//	@Value("${token.scope}")
//	private String tokenScope;
//
//	@Value("${token.client.secret}")
//	private String tokenClientSecret;
//
//	@Value("${token.client.id}")
//	private String tokenClientId;
//
//	@Value("${token.grant.type}")
//	private String tokenGrantType;
//
//
//	@Override
//	public LoginDetails getUserDetails(LoginRequestForUser loginRequest) {
//		// TODO Auto-generated method stub
//		return null;
//	}
//
//	@Override
//	public AuthResponse validateStockOneUserAndGenerateToken(LoginRequest request) {
//		// TODO Auto-generated method stub
//		return null;
//	}
//
//	@Override
//	public User validateToken(String token) {
//		// TODO Auto-generated method stub
//		return null;
//	}
//
//}
