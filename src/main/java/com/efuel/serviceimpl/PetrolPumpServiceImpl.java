package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.service.PetrolPumpService;
import jakarta.persistence.EntityNotFoundException;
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
import java.util.*;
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
	private final  PetrolPumpOperationalHoursRepository petrolPumpOperationalHoursRepository;
	private final DealerMarginRepository dealerMarginRepository;
	private final  NonFuelStockRepository nonfuelStockRepository;
	private final FuelStockRepository fuelStockRepository;
	private final FuelDetailsTableRepository fuelDetailsTableRepository;
	private final TransactionTypeRepository transactionTypeRepository;
	private final ProductsDetailsRepository productsDetailsRepository;
	private final AdminApprovalsRepository adminApprovalsRepository;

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

		for (PetrolPumpExcelDto dto : newEntries) {
			User user = User.builder().fullName(dto.getFullName()).emailId(dto.getEmailId()).mobile(dto.getMobile())
					.companyName(dto.getCompanyName()).address(dto.getAddress()).role(adminRole).status("ACTIVE")
					.password(encoder.encode("1234567")).isSubscribed(Boolean.TRUE).build();
			usersToSave.add(user);
		}

		List<User> savedUsers = userRepository.saveAll(usersToSave);

		for (int i = 0; i < savedUsers.size(); i++) {
			PetrolPumpExcelDto dto = newEntries.get(i);
			PetrolPump pump = PetrolPump.builder().petrolPumpName(dto.getCompanyName()).address(dto.getAddress())
					.companyEmail(dto.getEmailId()).OMC("")
					.build();
			pumpsToSave.add(pump);
		}

		List<PetrolPump> savedPumps = petrolPumpRepository.saveAll(pumpsToSave);


		for (int i = 0; i < savedUsers.size(); i++) {
			PetrolPumpEmployee mapping = PetrolPumpEmployee.builder().employeeId(savedUsers.get(i).getId())
					.petrolPumpId(savedPumps.get(i).getId()).build();
			mappings.add(mapping);
		}

		petrolPumpEmployeeRepository.saveAll(mappings);

		return "Upload successful. Records inserted: " + savedUsers.size();
	}

	@Transactional
	@Override
	public String performInitialSetup(InitialSetUpInput req) {


		if (req.getRequest() == null) {
			throw new IllegalArgumentException("Pump details are missing in request.");
		}

		PetrolPumpRequest pumpRequest = req.getRequest();
		PetrolPump pump;

		if (pumpRequest.getPetrolPumpId() != null) {
			pump = petrolPumpRepository.findById(pumpRequest.getPetrolPumpId())
					.orElseThrow(() -> new EntityNotFoundException("Petrol pump with ID " + pumpRequest.getPetrolPumpId() + " not found."));
		} else {
			pump = new PetrolPump();
		}
		pump.setLatitude(pumpRequest.getLatitude());
		pump.setLongitude(pumpRequest.getLongitude());
		pump.setPetrolPumpName(pumpRequest.getPetrolPumpName());
		pump.setAddress(pumpRequest.getAddress());
		pump.setCity(pumpRequest.getCity());
		pump.setState(pumpRequest.getState());
		pump.setOMC(pumpRequest.getOMC());
		pump.setCompanyEmail(pumpRequest.getCompanyEmail());
		pump.setZipCode(pumpRequest.getZipCode());

		PetrolPump savedPump = petrolPumpRepository.save(pump);

		List<String> fuelTypes = Optional.ofNullable(req.getFuelTypes())
				.map(types -> Arrays.asList(types.split(",")))
				.orElse(Collections.emptyList());

		List<FuelDetailsTable> fuelDetailsList = fuelTypes.stream().map(fuelType -> {
			FuelDetailsTable fuelDetails = new FuelDetailsTable();
			fuelDetails.setFuleType(fuelType.trim());
			fuelDetails.setPetrolPumpId(savedPump.getId());
			fuelDetails.setQuantity("1L");
			return fuelDetails;
		}).collect(Collectors.toList());

		fuelDetailsTableRepository.saveAll(fuelDetailsList);

		List<String> productNames = Optional.ofNullable(req.getNonFuelProducts())
				.map(products -> Arrays.asList(products.split(",")))
				.orElse(Collections.emptyList());

		List<ProductsDetails> productsList = productNames.stream().map(productName -> {
			ProductsDetails product = new ProductsDetails();
			product.setProductCategory(productName.trim());
			product.setPetrolPumpId(savedPump.getId());
			return product;
		}).collect(Collectors.toList());

		productsDetailsRepository.saveAll(productsList);

		List<FuelStockInput> fuelInputs = Optional.ofNullable(req.getFuelStorage()).orElse(Collections.emptyList());
		List<FuelStock> fuelStocks = fuelInputs.stream().map(input -> {
			FuelStock stock = new FuelStock();
			stock.setFuelType(input.getFuelType());
			stock.setTankCapacity(Optional.ofNullable(input.getTankCapacity()).orElse(0.0));
			stock.setTankNumber(Optional.ofNullable(input.getTankNumber()).orElse(0));
			stock.setCurrentStock(Optional.ofNullable(input.getCurrentStock()).orElse(0.0));
			stock.setPetrolPumpId(savedPump.getId());
			return stock;
		}).collect(Collectors.toList());

		fuelStockRepository.saveAll(fuelStocks);

		List<FuelPriceInput> fuelPriceInputs = Optional.ofNullable(req.getFuelPrice()).orElse(Collections.emptyList());

		List<FuelDetailsTable> fuelPrices = fuelPriceInputs.stream().map(input -> {
			FuelDetailsTable existingFuel = fuelDetailsTableRepository.findByFuleTypeAndPetrolPumpId(input.getFuelType(), savedPump.getId());

			if (existingFuel != null) {
				existingFuel.setPrice(Optional.ofNullable(input.getPrice()).orElse("1L"));
				return existingFuel;
			} else {
				FuelDetailsTable newFuel = new FuelDetailsTable();
				newFuel.setFuleType(input.getFuelType());
				newFuel.setPrice(Optional.ofNullable(input.getPrice()).orElse("1L"));
				newFuel.setPetrolPumpId(savedPump.getId());
				return newFuel;
			}
		}).collect(Collectors.toList());
		fuelDetailsTableRepository.saveAll(fuelPrices);


		List<DealerMarginInput> dealerMarginInputs = Optional.ofNullable(req.getDealerMargin()).orElse(Collections.emptyList());
		List<DealerMargin> dealerMargins = dealerMarginInputs.stream().map(input -> {
			DealerMargin margin = new DealerMargin();
			margin.setFuelType(input.getFuelType());
			margin.setNumber(Optional.ofNullable(input.getNumber()).orElse(null));
			return margin;
		}).collect(Collectors.toList());

		dealerMarginRepository.saveAll(dealerMargins);

		List<NonFuelStockInput> nonFuelInputs = Optional.ofNullable(req.getNonFuelStock()).orElse(Collections.emptyList());
		List<NonFuelStock> nonFuelStocks = nonFuelInputs.stream().map(input -> {
			NonFuelStock nonFuelStock = new NonFuelStock();
			nonFuelStock.setProductCategory(input.getCategory());
			nonFuelStock.setProductName(input.getProductName());
			nonFuelStock.setProductType(input.getProductType());
			nonFuelStock.setQuantity(Optional.ofNullable(input.getQuantity()).orElse(0));
			nonFuelStock.setExpiryDay(input.getExpirationDate());
			nonFuelStock.setPrice(input.getPrice());
			return nonFuelStock;
		}).collect(Collectors.toList());

		nonfuelStockRepository.saveAll(nonFuelStocks);

		List<OperationHourInput> operationHours = Optional.ofNullable(req.getOperationHours()).orElse(Collections.emptyList());

		List<PetrolPumpOperationalHours> shifts = operationHours.stream().map(hourInput -> {
			PetrolPumpOperationalHours shift = new PetrolPumpOperationalHours();
			shift.setShift1Start(hourInput.getShift1Start());
			shift.setShift1End(hourInput.getShift1End());
			shift.setShift2Start(hourInput.getShift2Start());
			shift.setShift2End(hourInput.getShift2End());
			shift.setShift3Start(hourInput.getShift3Start());
			shift.setShift3End(hourInput.getShift3End());
			shift.setPetrolPumpId(savedPump.getId());
			return shift;
		}).collect(Collectors.toList());

		petrolPumpOperationalHoursRepository.saveAll(shifts);

		List<String> transactionList = Optional.ofNullable(req.getPaymentMethod())
				.map(methods -> Arrays.asList(methods.split(",")))
				.orElse(Collections.emptyList());

		List<TransactionType> transactions = transactionList.stream().map(method -> {
			TransactionType transaction = new TransactionType();
			transaction.setPaymentType(method);
			transaction.setPetrolPumpId(savedPump.getId());
			return transaction;
		}).collect(Collectors.toList());
		transactionTypeRepository.saveAll(transactions);
		List<String> adminApprovalsList = Optional.ofNullable(req.getAdminApprovals())
				.map(approvals -> Arrays.asList(approvals.split(",")))
				.orElse(Collections.emptyList());

		List<AdminApprovals> approvals = adminApprovalsList.stream().map(approval -> {
			AdminApprovals adminApproval = new AdminApprovals();
			adminApproval.setApproveMandatory(approval.trim());
			adminApproval.setPetrolPumpId(savedPump.getId());
			return adminApproval;
		}).collect(Collectors.toList());

		adminApprovalsRepository.saveAll(approvals);

		return "Initial setup successful for pump: " + savedPump.getPetrolPumpName();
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
