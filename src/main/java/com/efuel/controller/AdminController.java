package com.efuel.controller;

import com.efuel.input.InitialSetUpInput;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import com.efuel.repository.PetrolPumpEmployeeRepository;
import com.efuel.repository.PetrolPumpRepository;
import com.efuel.repository.RoleRepository;
import com.efuel.repository.UserRepository;
import com.efuel.service.PetrolPumpService;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

import java.util.HashMap;
import java.util.Map;

@RestController
@Slf4j
@CrossOrigin(origins = "*")
@RequestMapping("/efuel/admin")
@RequiredArgsConstructor
public class AdminController {
	private final PetrolPumpService petrolPumpService;

	@PostMapping("/uploadExcelforAdmin")
	public String uploadExcelforAdmin(@RequestPart MultipartFile file) {
		return petrolPumpService.uploadPetrolPumpData(file);
	}

	@PostMapping("/initialsetup")
	public ResponseEntity<?> initialSetup(@RequestBody InitialSetUpInput req) {
		String message = petrolPumpService.performInitialSetup(req);
		Map<String, String> response = new HashMap<>();
		response.put("message", "Initial setup done successfully");

		return ResponseEntity.ok(response);
	}

}
