package com.efuel.controller;

import java.util.Collections;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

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

	@PostMapping("/login")
	public ResponseEntity<?> login(@RequestBody AuthRequest request) {
		try {
			User user = userRepository.findByEmailIdOrMobile(request.getEmailOrMobile()).orElse(null);
			if (user == null) {
				return ResponseEntity.status(HttpStatus.NOT_FOUND)
						.body(Collections.singletonMap("message", "User not found."));
			}

			// Fetch petrol pump ID
			Integer petrolPumpId = petrolPumpEmployeeRepository.findByEmployeeId(user.getId())
					.map(emp -> emp.getPetrolPumpId()).orElse(null);

			Authentication authentication = authenticationManager.authenticate(
					new UsernamePasswordAuthenticationToken(request.getEmailOrMobile(), request.getPassword()));

			UserDetails userDetails = userDetailsService.loadUserByUsername(request.getEmailOrMobile());
			String token = jwtUtil.generateToken(userDetails);

			// Build response
			AuthResponse response = new AuthResponse();
			response.setToken(token);
			response.setEmail(user.getEmailId());
			response.setName(user.getFullName());
			response.setUserId(user.getId());
			response.setRole(user.getRole().getRoleName().name());
			response.setPetrolpumpId(petrolPumpId);
			response.setProfilePicture(user.getProfilePicture());
			response.setMessage("Login successful");

			return ResponseEntity.ok(response);

		} catch (BadCredentialsException ex) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(Collections.singletonMap("message", "Incorrect password."));
		} catch (Exception ex) {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap("message", "Login failed: " + ex.getMessage()));
		}
	}

}
