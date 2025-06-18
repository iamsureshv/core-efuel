package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.DropDownUpdateInput;
import com.efuel.input.InitialSetUpInput;
import org.springframework.http.HttpStatus;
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

import java.util.Collections;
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

	@PutMapping("/subscriptiondeactive")
	public ResponseEntity<Map<String, String>> checkSubscriptionStatus(@RequestParam Integer petrolPumpId) {
		String message = petrolPumpService.checkAndUpdateSubscriptionStatus(petrolPumpId);
		return ResponseEntity.ok(Collections.singletonMap(EfuelConstants.MESSAGE, message));
	}

	@PostMapping("/initialsetup")
	public ResponseEntity<?> initialSetup(@RequestBody InitialSetUpInput req) {
		String message = petrolPumpService.performInitialSetup(req);
		Map<String, String> response = new HashMap<>();
		response.put(EfuelConstants.MESSAGE, "Initial setup done successfully");
		return ResponseEntity.ok(response);
	}

	@PutMapping("/dropdown/update")
	public ResponseEntity<Map<String, String>> updateDropdownValue(@RequestBody DropDownUpdateInput request) {
		try {
			boolean updated = petrolPumpService.updateDropdownValue(request.getKey(), request.getOldValue(),
					request.getNewValue(), request.getPumpId());

			Map<String, String> response = new HashMap<>();
			response.put(EfuelConstants.MESSAGE, updated
					? "Dropdown value updated successfully."
					: "Old value is currently in use and cannot be renamed.");

			return ResponseEntity.ok(response);
		} catch (Exception e) {
			Map<String, String> errorResponse = new HashMap<>();
			errorResponse.put(EfuelConstants.MESSAGE, "Error updating dropdown value: " + e.getMessage());
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(errorResponse);
		}
	}

	@DeleteMapping("/dropdown/delete")
	public ResponseEntity<Map<String, String>> deleteDropdownValue(@RequestParam String key,
																   @RequestParam String value,
																   @RequestParam Integer pumpId) {
		Map<String, String> response = new HashMap<>();
		boolean deleted = petrolPumpService.deleteDropdownValue(key, value, pumpId);
		if (deleted) {
			response.put(EfuelConstants.MESSAGE, "Dropdown value deleted successfully.");
			return ResponseEntity.ok(response);
		} else {
			response.put(EfuelConstants.MESSAGE, "Failed to delete dropdown value.");
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(response);
		}
	}


}
