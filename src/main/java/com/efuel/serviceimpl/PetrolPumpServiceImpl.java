package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.ExcelRowData;
import com.efuel.input.PetrolPumpExcelDto;
import com.efuel.input.PetrolPumpRequest;
import com.efuel.model.PetrolPump;
import com.efuel.model.PetrolPumpEmployee;
import com.efuel.model.Role;
import com.efuel.model.Roles;
import com.efuel.model.User;
import com.efuel.repository.PetrolPumpEmployeeRepository;
import com.efuel.repository.PetrolPumpRepository;
import com.efuel.repository.RoleRepository;
import com.efuel.repository.UserRepository;
import com.efuel.service.PetrolPumpService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class PetrolPumpServiceImpl implements PetrolPumpService {

	private final PetrolPumpRepository petrolPumpRepository;
	private final PetrolPumpEmployeeRepository petrolPumpEmployeeRepository;
	private final UserRepository userRepository;
	private final RoleRepository roleRepository;
	private final PasswordEncoder encoder;

	@Transactional(rollbackOn = Exception.class)
	@Override
	public Map<String, Object> registerPetrolPump(PetrolPumpRequest request) {
		try {
			if (isValidData(request)) {
				PetrolPump petrolPump = PetrolPump.builder().petrolPumpName(request.getPetrolPumpName())
						.address(request.getAddress()).city(request.getCity()).state(request.getState())
						.zipCode(request.getZipCode()).OMC(request.getOMC()).companyEmail(request.getCompanyEmail())
						.OMC(request.getOMC()).build();

				PetrolPump savePetrolPump = petrolPumpRepository.save(petrolPump);
				return Map.of(EfuelConstants.MESSAGE, "Petrol pump registered successfully");
			} else {
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}

		} catch (Exception e) {
			log.error("Error on registering petrol pump: {}", e.getMessage());
			throw e;
		}
	}

	private static boolean isValidData(PetrolPumpRequest request) {
		return request == null || request.getPetrolPumpName() == null || request.getCity() == null
				|| request.getState() == null || request.getAddress() == null || request.getZipCode() == null
				|| request.getOMC() == null || request.getCompanyEmail() == null || request.getUserId() == null;
	}

//	public void processExcel(MultipartFile file) throws IOException {
//		Workbook workbook = new XSSFWorkbook(file.getInputStream());
//		Sheet sheet = workbook.getSheetAt(0);
//
//		List<ExcelRowData> rowDataList = new ArrayList<>();
//		Set<String> userNameSet = new HashSet<>();
//		Set<String> roleSet = new HashSet<>();
//		Set<String> pumpKeySet = new HashSet<>(); // petrolPumpName+address
//
//		// 🔹 Step 1: Read data and sanitize
//		for (int i = 1; i <= sheet.getLastRowNum(); i++) {
//			Row row = sheet.getRow(i);
//			if (row == null)
//				continue;
//
//			ExcelRowData data = new ExcelRowData();
//			data.userName = row.getCell(0).getStringCellValue().trim();
//			data.password = row.getCell(1).getStringCellValue().trim();
//			data.roleName = row.getCell(2).getStringCellValue().trim();
//			data.companyName = row.getCell(3).getStringCellValue().trim();
//			data.petrolPumpName = row.getCell(4).getStringCellValue().trim().replaceAll("\\s+", "");
//			data.address = row.getCell(5).getStringCellValue().trim().replaceAll("\\s+", "");
//
//		//	data.mobile = UUID.randomUUID().toString().substring(0, 10); // Dummy value
//
//			userNameSet.add(data.userName);
//			roleSet.add(data.roleName);
//			rowDataList.add(data);
//		}
//
//		// 🔹 Step 2: Load existing users
//		List<User> existingUsers = userRepository.findAllByUserNameIn(userNameSet);
//		Map<String, User> userMap = existingUsers.stream()
//				.collect(Collectors.toMap(User::getUserName, Function.identity()));
//
//		// 🔹 Step 3: Load roles
//		Map<String, Role> roleMap = roleRepository.findAllByNameIn(roleSet).stream()
//				.collect(Collectors.toMap(Role::getName, Function.identity()));
//
//		List<User> usersToSave = new ArrayList<>();
//		List<PetrolPump> pumpsToSave = new ArrayList<>();
//
//		// 🔹 Step 4: Prepare user and pump objects
//		for (ExcelRowData data : rowDataList) {
//			User user = userMap.get(data.userName);
//			if (user == null) {
//				user = new User();
//				user.setFullName(data.userName);
//				user.set(data.userName);
//				user.setMobile(data.mobile);
//				user.setCompanyName(data.companyName);
//				user.setAddress(data.address);
//				user.setStatus("ACTIVE");
//				user.setRole(roleMap.get(data.roleName));
//				usersToSave.add(user);
//				userMap.put(data.userName, user);
//			}
//
//			String pumpKey = data.petrolPumpName + "_" + data.address;
//			if (!pumpKeySet.contains(pumpKey)) {
//				PetrolPump pump = PetrolPump.builder().petrolPumpName(data.petrolPumpName).OMC(data.companyName)
//						.address(data.address).userId(null) // Set later
//						.build();
//
//				pumpsToSave.add(pump);
//				data.pump = pump;
//				data.pumpKey = pumpKey;
//				pumpKeySet.add(pumpKey);
//			}
//		}
//
//		// 🔹 Step 5: Save new users
//		usersToSave = userRepository.saveAll(usersToSave);
//
//		// 🔹 Step 6: Refresh user map with IDs
//		for (User user : usersToSave) {
//			userMap.put(user.getUserName(), user);
//		}
//
//		// 🔹 Step 7: Assign userId to pump
//		for (ExcelRowData data : rowDataList) {
//			if (data.pump != null) {
//				Integer userId = userMap.get(data.userName).getId();
//				data.pump.setUserId(userId);
//			}
//		}
//
//		// 🔹 Step 8: Load existing pumps
//		List<PetrolPump> existingPumps = petrolPumpRepository.findAll();
//		Set<String> existingPumpKeys = existingPumps.stream()
//				.map(p -> p.getPetrolPumpName().replaceAll("\\s+", "") + "_" + p.getAddress().replaceAll("\\s+", ""))
//				.collect(Collectors.toSet());
//
//		// 🔹 Step 9: Filter final unique pumps to save
//		List<PetrolPump> finalPumpsToSave = rowDataList.stream().map(data -> data.pump).filter(Objects::nonNull)
//				.filter(p -> {
//					String key = p.getPetrolPumpName() + "_" + p.getAddress();
//					return !existingPumpKeys.contains(key);
//				}).collect(Collectors.toList());
//
//		List<PetrolPump> savedPumps = petrolPumpRepository.saveAll(finalPumpsToSave);
//
//		// 🔹 Step 10: Refresh pump list with DB-generated IDs
//		Map<String, PetrolPump> savedPumpMap = savedPumps.stream()
//				.collect(Collectors.toMap(p -> p.getPetrolPumpName() + "_" + p.getAddress(), Function.identity()));
//
//		// 🔹 Step 11: Map user to petrol pump in `PetrolPumpEmployee`
//		List<PetrolPumpEmployee> mappings = new ArrayList<>();
//		for (ExcelRowData data : rowDataList) {
//			User user = userMap.get(data.userName);
//			String key = data.petrolPumpName + "_" + data.address;
//			PetrolPump pump = savedPumpMap.getOrDefault(key, null);
//
//			// fallback if pump already existed
//			if (pump == null) {
//				pump = existingPumps.stream().filter(p -> key.equals(
//						p.getPetrolPumpName().replaceAll("\\s+", "") + "_" + p.getAddress().replaceAll("\\s+", "")))
//						.findFirst().orElse(null);
//			}
//
//			if (user != null && pump != null) {
//				PetrolPumpEmployee mapping = PetrolPumpEmployee.builder().employeeId(user.getId())
//						.petrolPumpId(pump.getId()).build();
//
//				mappings.add(mapping);
//			}
//		}
//
//		// 🔹 Step 12: Save mappings
//		petrolPumpEmployeeRepository.saveAll(mappings);
//
//		workbook.close();
//	}

	@Transactional
	@Override
	public String uploadPetrolPumpData(MultipartFile file) {
		List<PetrolPumpExcelDto> excelData = parseExcel(file);

		// Extract unique values
		List<String> allMobiles = excelData.stream().map(PetrolPumpExcelDto::getMobile).distinct().toList();
		List<String> allEmails = excelData.stream().map(PetrolPumpExcelDto::getEmailId).distinct().toList();
		List<String> allPetrolPumpMobile = excelData.stream().map(PetrolPumpExcelDto::getPetrolPumpMobile).distinct()
				.toList();

		// Fetch existing users and pumps
		List<String> existingUserMobiles = userRepository.findExistingMobiles(allMobiles);
		List<String> existingUserEmails = userRepository.findExistingEmails(allEmails);
		List<String> existingPumpMobiles = petrolPumpRepository.findExistingPumpEmails(allPetrolPumpMobile);

		// Filter DTOs: must not exist in either User or PetrolPump
		List<PetrolPumpExcelDto> newEntries = excelData.stream()
				.filter(dto -> !existingUserMobiles.contains(dto.getMobile())
						&& !existingUserEmails.contains(dto.getEmailId())
						&& !existingPumpMobiles.contains(dto.getMobile()))
				.toList();

		if (newEntries.isEmpty()) {
			return "No new records to upload. All entries already exist.";
		}

		Role adminRole = roleRepository.findByRoleName(Roles.ADMIN);

		List<User> usersToSave = new ArrayList<>();
		List<PetrolPump> pumpsToSave = new ArrayList<>();
		List<PetrolPumpEmployee> mappings = new ArrayList<>();

		// Step 1: Save Users
		for (PetrolPumpExcelDto dto : newEntries) {
			User user = User.builder().fullName(dto.getFullName()).emailId(dto.getEmailId()).mobile(dto.getMobile())
					.companyName(dto.getCompanyName()).address(dto.getAddress()).role(adminRole).status("ACTIVE")
					.password(encoder.encode(dto.getPassword())).build();
			usersToSave.add(user);
		}

		List<User> savedUsers = userRepository.saveAll(usersToSave);

		// Step 2: Save Pumps
		for (int i = 0; i < savedUsers.size(); i++) {
			PetrolPumpExcelDto dto = newEntries.get(i);
			PetrolPump pump = PetrolPump.builder().petrolPumpName(dto.getCompanyName()).address(dto.getAddress())
					.companyEmail(dto.getEmailId()).OMC("") // Fill if needed
					.build();
			pumpsToSave.add(pump);
		}

		List<PetrolPump> savedPumps = petrolPumpRepository.saveAll(pumpsToSave);

		// Step 3: Save Mappings
		for (int i = 0; i < savedUsers.size(); i++) {
			PetrolPumpEmployee mapping = PetrolPumpEmployee.builder().employeeId(savedUsers.get(i).getId())
					.petrolPumpId(savedPumps.get(i).getId()).build();
			mappings.add(mapping);
		}

		petrolPumpEmployeeRepository.saveAll(mappings);

		return "Upload successful. Records inserted: " + savedUsers.size();
	}

	public List<PetrolPumpExcelDto> parseExcel(MultipartFile file) {
		List<PetrolPumpExcelDto> list = new ArrayList<>();

		try (Workbook workbook = WorkbookFactory.create(file.getInputStream())) {
			Sheet sheet = workbook.getSheetAt(0); // Assuming single sheet

			for (int i = 1; i <= sheet.getLastRowNum(); i++) { // Skipping header row
				Row row = sheet.getRow(i);
				if (row == null)
					continue;

				PetrolPumpExcelDto dto = new PetrolPumpExcelDto();
				dto.setFullName(row.getCell(0).getStringCellValue().trim());
				dto.setEmailId(row.getCell(1).getStringCellValue().trim());
				dto.setMobile(row.getCell(2).getStringCellValue().trim());
				dto.setPetrolPumpMobile(row.getCell(3).getStringCellValue().trim());
				dto.setCompanyName(row.getCell(4).getStringCellValue().trim());
				dto.setAddress(row.getCell(5).getStringCellValue().trim());
				dto.setPassword(row.getCell(5).getStringCellValue().trim());

				list.add(dto);
			}
		} catch (IOException e) {
			throw new RuntimeException("Failed to parse Excel file", e);
		}

		return list;
	}

}
