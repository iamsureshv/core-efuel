package com.efuel.controller;

import java.util.*;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ResetPasswordInput;
import com.efuel.model.NonFuelStock;
import com.efuel.repository.NonFuelStockRepository;
import com.efuel.service.StockService;
import com.efuel.service.UserService;
import lombok.RequiredArgsConstructor;
import com.efuel.model.PetrolPumpEmployee;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.web.bind.annotation.*;
import com.efuel.input.AuthRequest;
import com.efuel.model.User;
import com.efuel.repository.PetrolPumpEmployeeRepository;
import com.efuel.repository.UserRepository;
import com.efuel.response.AuthResponse;
import com.efuel.security.CustomUserDetailsService;
import com.efuel.security.JwtUtil;

import lombok.extern.slf4j.Slf4j;

@RestController
@Slf4j
@RequestMapping("/efuel/auth")
@RequiredArgsConstructor
public class AuthController {
	@Autowired
	private UserRepository userRepository;

	@Autowired
	private AuthenticationManager authenticationManager;

	@Autowired
	private CustomUserDetailsService userDetailsService;
	@Autowired
	private PetrolPumpEmployeeRepository petrolPumpEmployeeRepository;

	@Autowired
	private JwtUtil jwtUtil;

	private final UserService userService;
	private final NonFuelStockRepository nonFuelStockRepository;
	private final StockService stockService;

	@PostMapping("/login")
	public ResponseEntity<?> login(@RequestBody AuthRequest request) {
		try {
			User user = userRepository.findByEmailIdOrMobile(request.getEmailOrMobile()).orElse(null);
			if (user == null) {
				return ResponseEntity.status(HttpStatus.NOT_FOUND)
						.body(Collections.singletonMap(EfuelConstants.MESSAGE,EfuelConstants.USER_NOT_FOUND ));
			}
			if (user.getDeviceId() == null || !user.getDeviceId().equals(request.getDeviceId())) {
				log.info("Updating deviceId from {} to {}", user.getDeviceId(), request.getDeviceId());
				user.setDeviceId(request.getDeviceId());
				userRepository.save(user);
			}

			Integer petrolPumpId = petrolPumpEmployeeRepository.findByEmployeeId(user.getId())
					.map(PetrolPumpEmployee::getPetrolPumpId).orElse(null);

			Authentication authentication = authenticationManager.authenticate(
					new UsernamePasswordAuthenticationToken(request.getEmailOrMobile(), request.getPassword()));

			UserDetails userDetails = userDetailsService.loadUserByUsername(request.getEmailOrMobile());
			String token = jwtUtil.generateToken(userDetails);
			AuthResponse response = new AuthResponse();
			response.setToken(token);
			response.setEmail(user.getEmailId());
			response.setName(user.getFullName());
			response.setUserId(user.getId());
			response.setRole(user.getRole().getRoleName().name());
			response.setPetrolpumpId(petrolPumpId);
			response.setProfilePicture(user.getProfilePicture());
			response.setIsFirstTimeLogin(user.getFirstTimeLogin());
			response.setMessage(EfuelConstants.LOGIN_SUCCESSFUL);
			return ResponseEntity.ok(response);
		} catch (BadCredentialsException ex) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(Collections.singletonMap(EfuelConstants.MESSAGE, "Incorrect password."));
		} catch (Exception ex) {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap(EfuelConstants.MESSAGE, "Login failed: " + ex.getMessage()));
		}
	}


	@PostMapping("/sendOtp")
	public ResponseEntity<?> sendOtpForForgotPassword(@RequestParam String emailId){
		try {
			Map<String, Object> response = userService.sendOtp(emailId);
			return ResponseEntity.ok(response);
		}catch (RuntimeException e){
			if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}else if (e.getMessage().equalsIgnoreCase(EfuelConstants.USER_NOT_FOUND)){
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}else {
				return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
		}
	}

	@PostMapping("/validateOtp")
	public ResponseEntity<?> validateOtp(@RequestParam String emailId, @RequestParam String otp){
		try {
			Map<String, Object> response = userService.validateOtp(emailId, otp);
			return ResponseEntity.ok(response);
		}catch (RuntimeException e){
			if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
			else if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_OTP_FOUND_FOR_THIS_EMAIL_OR_OTP_ALREADY_USED_EXPIRED)){
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
			else if (e.getMessage().equalsIgnoreCase(EfuelConstants.OTP_HAS_EXPIRED)) {
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			} else if (e.getMessage().equalsIgnoreCase(EfuelConstants.INVALID_OTP)) {
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			} else {
				return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
		}
	}


	@PutMapping("/resetPassword")
	public ResponseEntity<?> resetPassword(@RequestBody ResetPasswordInput resetPasswordInput){
		try {
			Map<String, Object> response = userService.resetPassword(resetPasswordInput);
			return ResponseEntity.ok(response);
		}catch (RuntimeException e){
			if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
			else if (e.getMessage().equalsIgnoreCase(EfuelConstants.USER_NOT_FOUND)){
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
			else {
				return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
		}
	}


	@Scheduled(cron = "0 0 8 * * *")
	void expiryStockAlertNotification(){
		List<NonFuelStock> nonFuelStocks= stockService.getExpiringStocksInNext10Days();
		if (CollectionUtils.isNotEmpty(nonFuelStocks)){
			Set<Integer> petrolPumpIds = new HashSet<>();
			for (NonFuelStock nonFuelStock : nonFuelStocks){
				petrolPumpIds.add(nonFuelStock.getPetrolPumpId());
			}

		}
	}

}
