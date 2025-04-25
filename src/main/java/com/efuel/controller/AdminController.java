package com.efuel.controller;

import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.efuel.repository.PetrolPumpEmployeeRepository;
import com.efuel.repository.PetrolPumpRepository;
import com.efuel.repository.RoleRepository;
import com.efuel.repository.UserRepository;
import com.efuel.service.PetrolPumpService;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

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
}
