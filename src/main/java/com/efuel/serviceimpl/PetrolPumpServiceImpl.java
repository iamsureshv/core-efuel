package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.AttendantListResponse;
import com.efuel.response.FuelPriceResponse;
import com.efuel.service.PetrolPumpService;
import com.efuel.util.EfuelUtil;
import jakarta.persistence.EntityNotFoundException;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.*;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Slf4j
@Service
@RequiredArgsConstructor
public class PetrolPumpServiceImpl implements PetrolPumpService {

	private final PetrolPumpRepository petrolPumpRepository;
	private final PetrolPumpEmployeeRepository petrolPumpEmployeeRepository;
	private final UserRepository userRepository;
	private final RoleRepository roleRepository;
	private final FuelSaleRepository fuelSaleRepository;
	private final NozzleRepository nozzleRepository;
	private final SaleCalculationRepository saleCalculationRepository;
	private final NozzleReadingRepository nozzleReadingRepository;
	private final FuelStockRepository fuelStockRepository;
	private final SalesPaymentRepository salesPaymentRepository;

	private final PasswordEncoder encoder;
	private final  PetrolPumpOperationalHoursRepository petrolPumpOperationalHoursRepository;
	private final SellerMarginRepository sellerMarginRepository;
	private final  NonFuelStockRepository nonfuelStockRepository;
	private final FuelDetailsTableRepository fuelDetailsTableRepository;
	private final TransactionTypeRepository transactionTypeRepository;
	private final ProductsDetailsRepository productsDetailsRepository;
	private final AdminApprovalsRepository adminApprovalsRepository;
	private final SubscriptionDetailsRepository subscriptionDetailsRepository;
	private final FuelApprovalRepository fuelApprovalRepository;
	private final FuelStockLogRepository fuelStockLogRepository;
	private final TankRepository tankRepository;
	private final  NonFuelStockRepository nonFuelStockRepository;
	private final NotificationDetailsRepository notificationDetailsRepository;
	private final UserNoticeMappingRepository userNoticeMappingRepository;
	private final PetrolPumpDropDownRepository petrolPumpDropDownRepository;
    private final DropDownRepository dropDownRepository;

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


	@Transactional
	@Override
	public String uploadPetrolPumpData(MultipartFile file) {
		List<PetrolPumpExcelDto> excelData = parseExcel(file);

		List<String> allMobiles = excelData.stream().map(PetrolPumpExcelDto::getMobile).distinct().toList();
		List<String> allEmails = excelData.stream().map(PetrolPumpExcelDto::getEmailId).distinct().toList();
		List<String> allPetrolPumpMobile = excelData.stream()
				.map(PetrolPumpExcelDto::getPetrolPumpMobile).distinct().toList();
		List<String> existingUserMobiles = userRepository.findExistingMobiles(allMobiles);
		List<String> existingUserEmails = userRepository.findExistingEmails(allEmails);
		List<String> existingPumpMobiles = petrolPumpRepository.findExistingPumpEmails(allPetrolPumpMobile);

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

		for (PetrolPumpExcelDto dto : newEntries) {
			User user = User.builder()
					.fullName(dto.getFullName())
					.emailId(dto.getEmailId())
					.mobile(dto.getMobile())
					.companyName(dto.getCompanyName())
					.designation(EfuelConstants.ADMIN)
					.address(dto.getAddress())
					.firstTimeLogin(Boolean.TRUE)
					.isInitialSetUp(Boolean.FALSE)
					.role(adminRole)
					.status(EfuelConstants.STATUS_ACTIVE)
					.password(encoder.encode("1234567"))
					.isSubscribed(Boolean.TRUE)
					.build();
			usersToSave.add(user);
		}

		List<User> savedUsers = userRepository.saveAll(usersToSave);

		for (int i = 0; i < savedUsers.size(); i++) {
			PetrolPumpExcelDto dto = newEntries.get(i);
			PetrolPump pump = PetrolPump.builder()
					.petrolPumpName(dto.getCompanyName())
					.address(dto.getAddress())
					.companyEmail(dto.getEmailId())
					.OMC("")
					.mobile(dto.getPetrolPumpMobile())
					.build();
			pumpsToSave.add(pump);
		}

		List<PetrolPump> savedPumps = petrolPumpRepository.saveAll(pumpsToSave);

		List<PetrolPumpEmployee> mappings = new ArrayList<>();
		for (int i = 0; i < savedUsers.size(); i++) {
			PetrolPumpEmployee mapping = PetrolPumpEmployee.builder()
					.employeeId(savedUsers.get(i).getId())
					.petrolPumpId(savedPumps.get(i).getId())
					.build();
			mappings.add(mapping);
		}

		petrolPumpEmployeeRepository.saveAll(mappings);
		List<SubscriptionDetails> subscriptionDetailsList = new ArrayList<>();
		for (int i = 0; i < savedPumps.size(); i++) {
			PetrolPumpExcelDto dto = newEntries.get(i);
			SubscriptionDetails subscription = new SubscriptionDetails();
			subscription.setPetrolPumpId(savedPumps.get(i).getId());
			subscription.setStatus(EfuelConstants.STATUS_ACTIVE);
			subscription.setSubscriptionStartDate(dto.getSubscriptionStartDate());
			subscription.setSubscriptionEndDate(dto.getSubscriptionEndDate());
			subscription.setSubscriptionType(dto.getSubscriptionType());
			subscriptionDetailsList.add(subscription);
		}

		subscriptionDetailsRepository.saveAll(subscriptionDetailsList);

		return "Upload successful. Records inserted: " + savedUsers.size();
	}

	@Transactional(rollbackOn = Exception.class)
	@Override
	public String performInitialSetup(InitialSetUpInput req) {
    try {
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

	// 1️⃣ Get input fuel types
	List<String> inputFuelTypes = Optional.ofNullable(req.getFuelTypes())
			.map(types -> Arrays.asList(types.split(",")))
			.orElse(Collections.emptyList())
			.stream()
			.map(String::trim)
			.filter(f -> !f.isBlank())
			.distinct()
			.toList();

	if (!inputFuelTypes.isEmpty()) {

		// 2️⃣ Get global dropdown for fuel_type
		Optional<Dropdown> globalDropdownOpt = dropDownRepository.findByKey("fuel_type");
		Set<String> globalValues = new HashSet<>();
		if (globalDropdownOpt.isPresent() && globalDropdownOpt.get().getValue() != null) {
			globalValues.addAll(Arrays.stream(globalDropdownOpt.get().getValue().split(","))
					.map(String::trim)
					.map(String::toLowerCase)
					.toList());
		}

		// 3️⃣ Get existing petrol pump dropdown
		PetrolPumpDropDown pumpDropdown = petrolPumpDropDownRepository
				.findByKeyAndPetrolPumpId("fuel_type", savedPump.getId())
				.orElseGet(() -> {
					PetrolPumpDropDown d = new PetrolPumpDropDown();
					d.setPetrolPumpId(savedPump.getId());
					d.setKey("fuel_type");
					d.setValue("");
					return d;
				});

		// 4️⃣ Extract existing base values (ignore #true)
		Set<String> existingPumpValues = new HashSet<>();
		if (pumpDropdown.getValue() != null && !pumpDropdown.getValue().isBlank()) {
			String[] parts = pumpDropdown.getValue().split(",");
			for (String part : parts) {
				String base = part.split("#")[0].trim(); // ignore #true
				existingPumpValues.add(base.toLowerCase());
			}
		}

		// 5️⃣ Process each input fuel type
		List<String> valuesToAdd = new ArrayList<>();
		List<FuelDetailsTable> fuelDetailsToSave = new ArrayList<>();

		for (String fuelType : inputFuelTypes) {
			String lowerFuelType = fuelType.toLowerCase();

			// ✅ Check in global dropdown and pump dropdown
			if (!globalValues.contains(lowerFuelType) && !existingPumpValues.contains(lowerFuelType)) {
				valuesToAdd.add(fuelType + "#true");
				existingPumpValues.add(lowerFuelType);
			}

			// Always add to FuelDetailsTable
			FuelDetailsTable fuelDetails = new FuelDetailsTable();
			fuelDetails.setFuelType(fuelType);
			fuelDetails.setPetrolPumpId(savedPump.getId());
			fuelDetails.setQuantity("1L");
			fuelDetailsToSave.add(fuelDetails);
		}

		// 6️⃣ Merge new values into existing petrol pump dropdown
		if (!valuesToAdd.isEmpty()) {
			String existingValues = Optional.ofNullable(pumpDropdown.getValue()).orElse("");
			List<String> allValues = new ArrayList<>();

			// Add existing values as-is
			if (!existingValues.isBlank()) {
				allValues.addAll(Arrays.stream(existingValues.split(","))
						.map(String::trim)
						.filter(s -> !s.isBlank())
						.toList());
			}

			// Add only new #true values
			allValues.addAll(valuesToAdd);

			pumpDropdown.setValue(String.join(",", allValues));
			petrolPumpDropDownRepository.save(pumpDropdown);
		}

		// 7️⃣ Save FuelDetailsTable
		if (!fuelDetailsToSave.isEmpty()) {
			fuelDetailsTableRepository.saveAll(fuelDetailsToSave);
		}
	}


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

    List<FuelStock> existingFuelStocks = fuelStockRepository.findByPetrolPumpId(savedPump.getId());
    Set<String> existingFuelKeys = existingFuelStocks.stream()
            .map(fs -> fs.getFuelType() + "|" + fs.getTankNumber())
            .collect(Collectors.toSet());

    List<FuelStock> newFuelStocks = fuelInputs.stream()
            .filter(input -> !existingFuelKeys.contains(input.getFuelType() + "|" + input.getTankNumber()))
            .map(input -> {
                FuelStock stock = new FuelStock();
                stock.setFuelType(input.getFuelType());
                stock.setTankCapacity(Optional.ofNullable(input.getTankCapacity()).orElse(0.0));
                stock.setTankNumber(Optional.ofNullable(input.getTankNumber()).orElse(0));
                stock.setCurrentStock(Optional.ofNullable(input.getCurrentStock()).orElse(0.0));
                stock.setStatus(EfuelConstants.STATUS_ACTIVE);
                stock.setPetrolPumpId(savedPump.getId());
                return stock;
            }).toList();

    if (!newFuelStocks.isEmpty()) {
        fuelStockRepository.saveAll(newFuelStocks);

        List<FuelStockLog> stockLogs = newFuelStocks.stream().map(stock -> {
            FuelStockLog log = new FuelStockLog();
            log.setFuelStockId(stock.getId());
            log.setTankNumber(stock.getTankNumber());
            log.setOpeningStock(stock.getCurrentStock());
            log.setClosingStock(stock.getCurrentStock());
            log.setCurrentStock(stock.getCurrentStock());
            log.setReceipt(stock.getCurrentStock());
            log.setDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0,10));
            return log;
        }).toList();

        fuelStockLogRepository.saveAll(stockLogs);
    }


    List<Tank> tanks = fuelInputs.stream().map(input -> {
        Tank tank = new Tank();
        tank.setTankNumber(input.getTankNumber());
        tank.setTankCapacity(input.getTankCapacity());
        tank.setFuelType(input.getFuelType());
        tank.setPetrolPumpId(savedPump.getId());
        return tank;
    }).toList();
    tankRepository.saveAll(tanks);

    List<FuelPriceInput> fuelPriceInputs = Optional.ofNullable(req.getFuelPrice()).orElse(Collections.emptyList());

    List<FuelDetailsTable> fuelPrices = fuelPriceInputs.stream().map(input -> {
        List<FuelDetailsTable> fuels = fuelDetailsTableRepository.findAllByFuelTypeAndPetrolPumpId(input.getFuelType(), savedPump.getId());
        if (!fuels.isEmpty()) {
            FuelDetailsTable existingFuel = fuels.get(0);
            Optional.ofNullable(input.getPrice()).ifPresent(existingFuel::setPrice);
            return existingFuel;
        } else {
            FuelDetailsTable newFuel = new FuelDetailsTable();
            newFuel.setFuelType(input.getFuelType());
            Optional.ofNullable(input.getPrice()).ifPresent(newFuel::setPrice);
            newFuel.setPetrolPumpId(savedPump.getId());
            return newFuel;
        }
    }).collect(Collectors.toList());
    fuelDetailsTableRepository.saveAll(fuelPrices);

    List<SellerMarginInput> sellerMarginInputs = Optional.ofNullable(req.getSellerMarginInputs()).orElse(Collections.emptyList());
    List<SellerMargin> sellerMargins = sellerMarginInputs.stream().map(input -> {
        SellerMargin margin = new SellerMargin();
        margin.setFuelType(input.getFuelType());
        margin.setNumber(input.getNumber());
        margin.setPetrolPumpId(savedPump.getId());
        Optional.ofNullable(input.getNumber()).ifPresent(margin::setNumber);
        return margin;
    }).collect(Collectors.toList());
    sellerMarginRepository.saveAll(sellerMargins);

  List<NonFuelStockInput> nonFuelInputs = Optional.ofNullable(req.getNonFuelStock()).orElse(Collections.emptyList());
      
	updatePetrolPumpDropdownIfMissing("productCategory", nonFuelInputs, savedPump.getId());
	updatePetrolPumpDropdownIfMissing("productType", nonFuelInputs, savedPump.getId());
	updatePetrolPumpDropdownIfMissing("productName", nonFuelInputs, savedPump.getId());

	List<NonFuelStock> existingNonFuelStocks = nonfuelStockRepository.findByPetrolPumpId(savedPump.getId());
    Set<String> existingNonFuelKeys = existingNonFuelStocks.stream()
            .map(nfs -> nfs.getProductCategory() + "|" + nfs.getProductType() + "|" + nfs.getProductName())
            .collect(Collectors.toSet());

    List<NonFuelStock> nonFuelStocks = new ArrayList<>();
    List<ProductsDetails> additionalProducts = new ArrayList<>();

    for (NonFuelStockInput input : nonFuelInputs) {
        String key = input.getCategory() + "|" + input.getProductType() + "|" + input.getProductName();
        if (!existingNonFuelKeys.contains(key)) {
            NonFuelStock nonFuelStock = new NonFuelStock();
            nonFuelStock.setProductCategory(input.getCategory());
            nonFuelStock.setProductName(input.getProductName());
            nonFuelStock.setProductType(input.getProductType());
            nonFuelStock.setQuantity(Optional.ofNullable(input.getQuantity()).orElse(0.0));
            nonFuelStock.setExpiryDay(input.getExpirationDate());
            nonFuelStock.setPrice(input.getPrice());
            nonFuelStock.setPetrolPumpId(savedPump.getId());
            nonFuelStock.setStatus(EfuelConstants.STATUS_ACTIVE);
            nonFuelStocks.add(nonFuelStock);
        }

        ProductsDetails existingProduct = productsDetailsRepository
                .findByPetrolPumpIdAndProductCategoryAndProductTypeAndProductName(
                        savedPump.getId(),
                        input.getCategory(),
                        input.getProductType(),
                        input.getProductName()
                );


        if (existingProduct == null) {
            ProductsDetails product = new ProductsDetails();
            product.setProductCategory(resolveDropdownValue("productCategory", input.getCategory(), savedPump.getId()));
            product.setProductType(resolveDropdownValue("productType", input.getProductType(), savedPump.getId()));
            product.setProductName(resolveDropdownValue("productName", input.getProductName(), savedPump.getId()));
            product.setQuantity(String.valueOf(input.getQuantity()));
            product.setPetrolPumpId(savedPump.getId());
            product.setPrice(input.getPrice());
            additionalProducts.add(product);
        } else {
            if (existingProduct.getProductType() == null || existingProduct.getProductType().isBlank()) {
                existingProduct.setProductType(resolveDropdownValue("productType", input.getProductType(), savedPump.getId()));
            }
            if (existingProduct.getProductName() == null || existingProduct.getProductName().isBlank()) {
                existingProduct.setProductName(resolveDropdownValue("productName", input.getProductName(), savedPump.getId()));
            }
            existingProduct.setQuantity(String.valueOf(input.getQuantity()));
            existingProduct.setPrice(input.getPrice());
            productsDetailsRepository.save(existingProduct);
        }
    }

    if (!nonFuelStocks.isEmpty()) {
        nonfuelStockRepository.saveAll(nonFuelStocks);
    }
    if (!additionalProducts.isEmpty()) {
        productsDetailsRepository.saveAll(additionalProducts);
    }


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

    List<String> uniqueMethods = transactionList.stream().map(String::trim).distinct().toList();
    List<String> existingMethods = transactionTypeRepository.findByPetrolPumpIdAndPaymentTypeIn(savedPump.getId(), uniqueMethods).stream().map(txn -> txn.getPaymentType().trim()).toList();
    List<TransactionType> newTransactions = uniqueMethods.stream().filter(method -> !existingMethods.contains(method)).map(method -> {
        TransactionType txn = new TransactionType();
        txn.setPaymentType(method);
        txn.setPetrolPumpId(savedPump.getId());
        txn.setIsActive(true);
        return txn;
    }).toList();
    if (!newTransactions.isEmpty()) {
        transactionTypeRepository.saveAll(newTransactions);
    }

    String paymentMethodValues = String.join(",", uniqueMethods);
    updatePetrolPumpDropdown("payment_type", paymentMethodValues, savedPump.getId());

    List<String> adminApprovalsList = Optional.ofNullable(req.getAdminApprovals())
            .map(approvals -> Arrays.asList(approvals.split(",")))
            .orElse(Collections.emptyList());
    List<String> uniqueApprovals = adminApprovalsList.stream().map(String::trim).distinct().toList();
    List<String> existingApprovals = adminApprovalsRepository.findByPetrolPumpIdAndApproveMandatoryIn(savedPump.getId(), uniqueApprovals).stream().map(AdminApprovals::getApproveMandatory).map(String::trim).toList();
    List<AdminApprovals> newApprovals = uniqueApprovals.stream().filter(appr -> !existingApprovals.contains(appr)).map(appr -> {
        AdminApprovals approval = new AdminApprovals();
        approval.setApproveMandatory(appr);
        approval.setPetrolPumpId(savedPump.getId());
        approval.setIsActive(true);
        return approval;
    }).toList();
    if (!newApprovals.isEmpty()) {
        adminApprovalsRepository.saveAll(newApprovals);
    }

    Integer userId = pumpRequest.getUserId();
    if (userId != null) {
        User user = userRepository.findById(userId).orElseThrow(() -> new EntityNotFoundException("User with ID " + userId + " not found."));
        user.setFirstTimeLogin(Boolean.TRUE);
        user.setIsInitialSetUp(Boolean.TRUE);
        user.setIsSubscribed(Boolean.TRUE);
        userRepository.save(user);
    }

    return "Initial setup submitted successfully.";

}
catch (IllegalArgumentException | EntityNotFoundException ex) {
    return "Failed: " + ex.getMessage();
} catch (Exception ex) {
    return "An unexpected error occurred during initial setup. Please try again later.";
}


	}

	private String resolveDropdownValue(String key, String rawInput, Integer pumpId) {
		if (rawInput == null || rawInput.isBlank()) return null;

		String trimmedValue = rawInput.trim();
		String baseValue = trimmedValue.toLowerCase();

		boolean existsInProductDetails = switch (key) {
			case "productCategory" ->
					productsDetailsRepository.existsByPetrolPumpIdAndProductCategoryIgnoreCase(pumpId, trimmedValue);
			case "productType" ->
					productsDetailsRepository.existsByPetrolPumpIdAndProductTypeIgnoreCase(pumpId, trimmedValue);
			case "productName" ->
					productsDetailsRepository.existsByPetrolPumpIdAndProductNameIgnoreCase(pumpId, trimmedValue);
			default -> false;
		};

		if (existsInProductDetails) {
			return trimmedValue;
		}

		Optional<PetrolPumpDropDown> dropdownOpt = petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, pumpId);
		if (dropdownOpt.isPresent() && dropdownOpt.get().getValue() != null) {
			List<String> existingValues = Arrays.stream(dropdownOpt.get().getValue().split("[,|]"))
					.map(s -> s.split("#")[0].trim().toLowerCase())
					.toList();

			if (existingValues.contains(baseValue)) {
				return trimmedValue;
			}
		}
		return trimmedValue + "#true";
	}


	public void updatePetrolPumpDropdown(String key, String value, Integer petrolPumpId) {
		Optional<PetrolPumpDropDown> existingEntryOpt = petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, petrolPumpId);
		PetrolPumpDropDown entry = existingEntryOpt.orElseGet(PetrolPumpDropDown::new);
		entry.setKey(key);
		entry.setValue(value);
		entry.setPetrolPumpId(petrolPumpId);
		petrolPumpDropDownRepository.save(entry);
	}
//
//	private void updatePetrolPumpDropdownIfMissing(String key, List<NonFuelStockInput> nonFuelInputs, Integer petrolPumpId) {
//		if (nonFuelInputs == null || nonFuelInputs.isEmpty()) return;
//
//		String snakeKey = toSnakeCase(key);
//		System.err.println(snakeKey);
//
//		// Fetch existing dropdown for this key, or create new
//		PetrolPumpDropDown dropdown = petrolPumpDropDownRepository
//				.findByKeyAndPetrolPumpId(snakeKey, petrolPumpId)
//				.orElseGet(() -> {
//					PetrolPumpDropDown d = new PetrolPumpDropDown();
//					d.setKey(snakeKey);
//					d.setPetrolPumpId(petrolPumpId);
//					d.setValue(""); // start empty
//					return d;
//				});
//
//		// Fetch all dropdowns for this petrol pump to prevent duplicates across keys
//		List<PetrolPumpDropDown> allDropdowns = petrolPumpDropDownRepository.findByPetrolPumpId(petrolPumpId);
//		Set<String> existingBaseValues = allDropdowns.stream()
//				.flatMap(d -> Arrays.stream(d.getValue().split(",")))
//				.map(v -> v.split("#")[0].trim().toLowerCase()) // only value, ignore #true
//				.filter(s -> !s.isEmpty())
//				.collect(Collectors.toSet());
//
//		// Collect new values that are not already present in any dropdown
//		List<String> newDropdownValues = new ArrayList<>();
//		for (NonFuelStockInput input : nonFuelInputs) {
//			String value = switch (snakeKey) {
//				case "product_category" -> input.getCategory();
//				case "product_type"     -> input.getProductType();
//				case "product_name"     -> input.getProductName();
//				default -> null;
//			};
//
//			if (value != null && !value.isBlank()) {
//				String cleanValue = value.trim();
//				if (!existingBaseValues.contains(cleanValue.toLowerCase())) {
//					newDropdownValues.add(cleanValue + "#true"); // mark only new ones
//					existingBaseValues.add(cleanValue.toLowerCase()); // avoid duplicates in same run
//				}
//			}
//		}
//
//		// Merge: existing dropdown values (keep original #true) + new ones
//		List<String> existingValues = new ArrayList<>();
//		if (dropdown.getValue() != null && !dropdown.getValue().isBlank()) {
//			existingValues.addAll(Arrays.asList(dropdown.getValue().split(",")));
//		}
//
//		existingValues.addAll(newDropdownValues);
//		dropdown.setValue(String.join(",", existingValues));
//
//		// Save updated dropdown
//		petrolPumpDropDownRepository.save(dropdown);
//	}
//
//	private String toSnakeCase(String key) {
//		return key.replaceAll("([a-z])([A-Z]+)", "$1_$2").toLowerCase();
//	}


	private void updatePetrolPumpDropdownIfMissing(String key, List<NonFuelStockInput> nonFuelInputs, Integer petrolPumpId) {
		if (nonFuelInputs == null || nonFuelInputs.isEmpty()) return;

		String snakeKey = toSnakeCase(key);

		// Fetch existing dropdown for this petrol pump key
		PetrolPumpDropDown dropdown = petrolPumpDropDownRepository
				.findByKeyAndPetrolPumpId(snakeKey, petrolPumpId)
				.orElseGet(() -> {
					PetrolPumpDropDown d = new PetrolPumpDropDown();
					d.setKey(snakeKey);
					d.setPetrolPumpId(petrolPumpId);
					d.setValue("");
					return d;
				});

		// ✅ Fetch master values only for product_category
		Set<String> masterValues = new HashSet<>();
		if ("product_category".equals(snakeKey)) {
			Dropdown masterDropdown = dropDownRepository
					.findByKey(snakeKey)  // just fetch by key
					.orElse(null);
			if (masterDropdown != null && masterDropdown.getValue() != null && !masterDropdown.getValue().isBlank()) {
				masterValues.addAll(Arrays.stream(masterDropdown.getValue().split(","))
						.map(v -> v.trim().toLowerCase())
						.filter(s -> !s.isEmpty())
						.toList());
			}
		}

		// ✅ Collect fresh values (ignore old DB values completely)
		Set<String> finalValues = new HashSet<>();

		for (NonFuelStockInput input : nonFuelInputs) {
			String value = switch (snakeKey) {
				case "product_category" -> input.getCategory();
				case "product_type"     -> input.getProductType();
				case "product_name"     -> input.getProductName();
				default -> null;
			};

			if (value != null && !value.isBlank()) {
				String cleanValue = value.trim();
				String lowerValue = cleanValue.toLowerCase();

				boolean shouldAdd;
				if ("product_category".equals(snakeKey)) {
					// Only if NOT in master
					shouldAdd = !masterValues.contains(lowerValue);
				} else {
					shouldAdd = true; // always allow for other keys
				}

				if (shouldAdd) {
					finalValues.add(cleanValue + "#true");
				}
			}
		}

		// ✅ Save only fresh values
		dropdown.setValue(String.join(",", finalValues));
		petrolPumpDropDownRepository.save(dropdown);
	}

	private String toSnakeCase(String key) {
		return key.replaceAll("([a-z])([A-Z]+)", "$1_$2").toLowerCase();
	}



	public String checkAndUpdateSubscriptionStatus(Integer petrolPumpId) {
		Optional<SubscriptionDetails> optional = subscriptionDetailsRepository.findByPetrolPumpId(petrolPumpId);

		if (optional.isEmpty()) {
			return "Error: No subscription found for the given petrol pump ID.";
		}

		SubscriptionDetails subscription = optional.get();
		String todayStr = LocalDate.now(ZoneId.of("Asia/Kolkata")).format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));
		String endDateStr = subscription.getSubscriptionEndDate();

		try {
			DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
			LocalDate today = LocalDate.parse(todayStr, formatter);
			LocalDate endDate = LocalDate.parse(endDateStr, formatter);

			if (endDate.isBefore(today)) {
				if ("ACTIVE".equalsIgnoreCase(subscription.getStatus())) {
					subscription.setStatus("INACTIVE");
					subscriptionDetailsRepository.save(subscription);
					return "Subscription expired and deactivated.";
				} else {
					return "Subscription already inactive.";
				}
			} else {
				return "Subscription is still active.";
			}
		} catch (DateTimeParseException ex) {
			return "Error: Invalid date format for subscription end date or current date.";
		}
	}

	@Override
	public Map<String, Object> updateFuelPrice(List<FuelPriceInput> fuelPriceInputs, String action) {
        if (action.equalsIgnoreCase("create")){
            Set<String> processedKeys = new HashSet<>();
            List<String> updatedFuelTypes = new ArrayList<>();


            for (FuelPriceInput fuelPriceInput : fuelPriceInputs) {
                try {
                    if (fuelPriceInput == null || fuelPriceInput.getPrice() == null
                            || fuelPriceInput.getFuelType() == null
                            || fuelPriceInput.getPetrolPumpId() == null
                            || fuelPriceInput.getUserId() == null) {
                        throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
                    }

                    String uniqueKey = fuelPriceInput.getFuelType() + "-" + fuelPriceInput.getPetrolPumpId();

                    if (processedKeys.contains(uniqueKey)) {
                        continue;
                    }

                    processedKeys.add(uniqueKey);

                    User user = userRepository.findById(fuelPriceInput.getUserId())
                            .orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));

                    if (user.getRole().getId() == 1) {
                        FuelApproval existingApproval = fuelApprovalRepository
                                .findByFuelTypeAndPetrolPumpIdAndStatusPending(
                                        fuelPriceInput.getPetrolPumpId(), fuelPriceInput.getFuelType());
                        if (existingApproval != null) {
                            throw new RuntimeException("You have already raised a request for fuelType: "
                                    + fuelPriceInput.getFuelType());
                        }

                        FuelApproval approval = FuelApproval.builder()
                                .price(fuelPriceInput.getPrice())
                                .fuelType(fuelPriceInput.getFuelType())
                                .remark(fuelPriceInput.getRemark())
                                .petrolPumpId(fuelPriceInput.getPetrolPumpId())
                                .userId(fuelPriceInput.getUserId())
                                .date(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0, 10))
                                .status(EfuelConstants.PENDING)
                                .build();
                        fuelApprovalRepository.save(approval);

                        updatedFuelTypes.add(fuelPriceInput.getFuelType());
                        sendNotificationOfFuelPrice(fuelPriceInput.getUserId(),fuelPriceInput.getPetrolPumpId(),fuelPriceInput.getFuelType(),fuelPriceInput.getPrice());

                    }

                    else if (user.getRole().getId() == 3) {

                        FuelApproval approval = FuelApproval.builder()
                                .price(fuelPriceInput.getPrice())
                                .fuelType(fuelPriceInput.getFuelType())
                                .remark(fuelPriceInput.getRemark())
                                .petrolPumpId(fuelPriceInput.getPetrolPumpId())
                                .userId(fuelPriceInput.getUserId())
                                .date(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0, 10))
                                .status(EfuelConstants.APPROVED)
                                .build();
                        fuelApprovalRepository.save(approval);

                        FuelDetailsTable fuelDetailsTable = fuelDetailsTableRepository
                                .findByFuelTypeAndPetrolPumpId(fuelPriceInput.getFuelType(), fuelPriceInput.getPetrolPumpId());
                        if (fuelDetailsTable != null) {
                            fuelDetailsTable.setPrice(fuelPriceInput.getPrice());
                            fuelDetailsTableRepository.save(fuelDetailsTable);

                            updatedFuelTypes.add(fuelPriceInput.getFuelType());

                            sendNotificationOfFuelPrice(fuelPriceInput.getUserId(),fuelPriceInput.getPetrolPumpId(),fuelPriceInput.getFuelType(),fuelPriceInput.getPrice());

                        } else {
                            throw new RuntimeException("Fuel details not found for this petrol pump and fuel type.");
                        }
                    }

                } catch (Exception e) {
                    log.error("Error on updating fuel price: {}", e.getMessage());
                    return Map.of(
                            EfuelConstants.MESSAGE, e.getMessage(),
                            EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
                    );
                }
            }

            if (updatedFuelTypes.isEmpty()) {
                return Map.of(
                        EfuelConstants.MESSAGE, "No fuel prices were updated.",
                        EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
                );
            } else {
                return Map.of(
                        EfuelConstants.MESSAGE, "Fuel prices updated successfully for: " + String.join(", ", updatedFuelTypes),
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            }
        }
        if (action.equalsIgnoreCase("update")) {

            FuelPriceInput fuelPriceInput = fuelPriceInputs.get(0);
            try{

                User user = userRepository.findById(fuelPriceInput.getUserId())
                        .orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));

                if (user.getRole().getId()  == 1) {
                    FuelApproval fuelApproval = fuelApprovalRepository.findById(fuelPriceInput.getId()).orElseThrow(() -> new RuntimeException("Fuel approval not found"));
                    if (fuelApproval.getStatus().equalsIgnoreCase(EfuelConstants.PENDING)) {
                        fuelApproval.setPrice(fuelPriceInput.getPrice());
                        fuelApproval.setRemark(fuelPriceInput.getRemark());
                        fuelApprovalRepository.save(fuelApproval);
                        return Map.of(EfuelConstants.MESSAGE, "Fuel price update request updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                    } else {
                        return Map.of(EfuelConstants.MESSAGE, "You can update only pending request", EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
                    }
                }

                if (user.getRole().getId() == 3) {
                    FuelApproval fuelApproval = fuelApprovalRepository.findById(fuelPriceInput.getId()).orElseThrow(() -> new RuntimeException("Fuel approval not found"));
                    if (fuelApproval.getStatus().equalsIgnoreCase(EfuelConstants.PENDING)) {
                        fuelApproval.setPrice(fuelPriceInput.getPrice());
                        fuelApproval.setRemark(fuelPriceInput.getRemark());
                        fuelApproval.setStatus(EfuelConstants.APPROVED);
                        fuelApprovalRepository.save(fuelApproval);
                        FuelDetailsTable fuelDetailsTable = fuelDetailsTableRepository.findByFuelTypeAndPetrolPumpId(fuelApproval.getFuelType(), fuelApproval.getPetrolPumpId());
                        fuelDetailsTable.setPrice(fuelPriceInput.getPrice());
                        fuelDetailsTableRepository.save(fuelDetailsTable);
                        return Map.of(EfuelConstants.MESSAGE, "Fuel price updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
                    } else {
                        return Map.of(EfuelConstants.MESSAGE, "You can update only pending request", EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
                    }
                }

            } catch (Exception e) {
                return Map.of(
                        EfuelConstants.MESSAGE, e.getMessage(),
                        EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
                );
            }

        }
        return Map.of(EfuelConstants.MESSAGE, "Please provide valid action", EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);

    }

private void sendNotificationOfFuelPrice(Integer userId, Integer petrolPumpId, String fuelType, Double price) {
    try {
        User senderUser = userRepository.findById(userId)
                .orElseThrow(() -> new RuntimeException("Sender user not found for ID: " + userId));

        // ✅ Fetch only ACTIVE Admin(s) for this petrol pump
        List<User> recipients = userRepository.findAllAdminByPetrolPumpIds(Set.of(petrolPumpId));

        if (recipients == null || recipients.isEmpty()) {
            log.warn("No active Admins found for petrol pump ID: {}", petrolPumpId);
            return;
        }

        // ✅ Exclude the sender themselves
        recipients = recipients.stream()
                .filter(r -> !r.getId().equals(userId))
                .toList();

        if (recipients.isEmpty()) {
            log.warn("Only sender user {} is admin, skipping notification.", userId);
            return;
        }

        String roleName = String.valueOf(senderUser.getRole().getRoleName());

        String title = "Fuel Price Update - " + fuelType;
        String body = String.format(
                "A %s has updated the price of %s to ₹%.2f",
                roleName, fuelType, price
        );

        // ✅ Save notification details
        NotificationDetails notificationDetails = new NotificationDetails();
        notificationDetails.setTitle(title);
        notificationDetails.setSubject(body);
        notificationDetails.setNotificationType("Fuel Price Update");
        notificationDetails.setStatus("Info");
        notificationDetails.setPetrolPumpId(petrolPumpId);
        notificationDetails = notificationDetailsRepository.save(notificationDetails);

        log.info("Sending fuel price notification to Admins of petrol pump {}", petrolPumpId);

        // ✅ Map notification to Admin(s), excluding sender
        List<UserNoticeMapping> mappings = new ArrayList<>();
        for (User recipient : recipients) {
            UserNoticeMapping mapping = new UserNoticeMapping();
            mapping.setSenderId(userId);
            mapping.setReceiverId(recipient.getId());
            mapping.setNotificationId(notificationDetails.getId());
            mapping.setIsRead(false);
            mappings.add(mapping);
        }
        userNoticeMappingRepository.saveAll(mappings);

        // ✅ Collect device tokens for push notification
        List<String> deviceTokens = recipients.stream()
                .map(User::getDeviceId)
                .filter(Objects::nonNull)
                .filter(token -> !token.isEmpty())
                .toList();

        if (deviceTokens.isEmpty()) {
            log.warn("No device tokens found for Admins at petrol pump ID: {}", petrolPumpId);
            return;
        }

        NotificationRequestNew request = new NotificationRequestNew();
        request.setTitle(title);
        request.setBody(body);
        request.setDeviceTokens(deviceTokens);
        request.setData(Map.of("action", "Fuel Price Updated"));

        log.info("Sending push notification to Admin devices: {}", deviceTokens);
        String result = PushNotificationService.sendNotificationToMultipleDevices(request);
        log.info("Push notification result: {}", result);

    } catch (Exception e) {
        log.error("Error sending fuel price notification: {}", e.getMessage(), e);
    }
}



    @Transactional(rollbackOn = Exception.class)
	@Override
	public Map<String, Object> approveOrRejectFuelPriceRequest(Integer id, String status, String remark) {
        try {
			if (id == null || status == null){
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}
			FuelApproval fuelApproval = fuelApprovalRepository.findById(id).orElseThrow(()-> new RuntimeException("Fuel approval not found"));
			if (status.equalsIgnoreCase(EfuelConstants.APPROVED)){
				fuelApproval.setStatus(EfuelConstants.APPROVED);
				FuelApproval saveFuelApproval  = fuelApprovalRepository.save(fuelApproval);
				FuelDetailsTable fuelDetailsTable = fuelDetailsTableRepository.findByFuelTypeAndPetrolPumpId(fuelApproval.getFuelType(), fuelApproval.getPetrolPumpId());
				fuelDetailsTable.setPrice(saveFuelApproval.getPrice());
				fuelDetailsTableRepository.save(fuelDetailsTable);
				sendApproveOrRejectFuelPriceRequest(fuelApproval.getPetrolPumpId(),
						fuelApproval.getFuelType(),
						fuelApproval.getPrice(),
						EfuelConstants.APPROVED);
				return Map.of(EfuelConstants.MESSAGE, "Fuel updated request approved successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
			} else if (status.equalsIgnoreCase(EfuelConstants.REJECTED)) {
				if (remark == null){
					throw new RuntimeException("Please provide remark for reject");
				}
				fuelApproval.setStatus(EfuelConstants.REJECTED);
				fuelApprovalRepository.save(fuelApproval);
				sendApproveOrRejectFuelPriceRequest(fuelApproval.getPetrolPumpId(),
						fuelApproval.getFuelType(),
						fuelApproval.getPrice(),
						EfuelConstants.REJECTED);
				return Map.of(EfuelConstants.MESSAGE, "Fuel updated request rejected successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
			}
			return Map.of(EfuelConstants.MESSAGE, "Please provide valid action", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
			log.error("Error on approving or rejecting fuel price update request: {}", e.getMessage());
            throw e;
        }
    }

	private void sendApproveOrRejectFuelPriceRequest(Integer petrolPumpId, String fuelType, Double price, String action) {
		try {
			// Find all managers of the petrol pump (assuming roleId = 1 is Manager)
			List<User> managers = userRepository.findManagersByPetrolPumpId(petrolPumpId);

			if (managers == null || managers.isEmpty()) {
				log.warn("No managers found for petrol pump {}", petrolPumpId);
				return;
			}

			String title = "Fuel Price " + action;
			String body = String.format("Fuel type %s price update %s. New Price: %.2f",
					fuelType, action.toLowerCase(), price);

			// Save notification in DB
			NotificationDetails notification = new NotificationDetails();
			notification.setTitle(title);
			notification.setSubject(body);
			notification.setNotificationType("Fuel Price Update");
			notification.setStatus("Completed");
			notification.setPetrolPumpId(petrolPumpId);
			notification = notificationDetailsRepository.save(notification);

			List<UserNoticeMapping> mappings = new ArrayList<>();
			for (User manager : managers) {
				UserNoticeMapping mapping = new UserNoticeMapping();
				mapping.setSenderId(null); // system notification
				mapping.setReceiverId(manager.getId());
				mapping.setNotificationId(notification.getId());
				mapping.setIsRead(false);
				mappings.add(mapping);
			}
			userNoticeMappingRepository.saveAll(mappings);

			// Push notification to devices
			List<String> deviceTokens = managers.stream()
					.map(User::getDeviceId)
					.filter(Objects::nonNull)
					.filter(token -> !token.isEmpty())
					.toList();

			if (!deviceTokens.isEmpty()) {
				NotificationRequestNew request = new NotificationRequestNew();
				request.setTitle(title);
				request.setBody(body);
				request.setDeviceTokens(deviceTokens);
				request.setData(Map.of("action", "FuelPrice" + action));

				PushNotificationService.sendNotificationToMultipleDevices(request);
			}

			log.info("Fuel price {} notification sent to managers of petrol pump {}", action, petrolPumpId);

		} catch (Exception e) {
			log.error("Error while sending fuel price {} notification: {}", action, e.getMessage(), e);
		}
	}

	@Override
	public Map<String, Object> getAllFuelTypeOfPetrolPump(Integer petrolPumpId) {
		try {
			if (petrolPumpId == null){
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}
			List<String> fuelTypeList = fuelDetailsTableRepository.findFuelTypeByPetrolPumpId(petrolPumpId);
			if (CollectionUtils.isNotEmpty(fuelTypeList)){
				return Map.of(EfuelConstants.MESSAGE, "All fuel type list.", "fuel_list",fuelTypeList, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
			}
			return Map.of(EfuelConstants.MESSAGE, "No fuel type list found", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
		} catch (Exception e) {
			log.error("Error on getting fuel details: {}", e.getMessage());
			throw e;
		}
	}

	@Override
	public Map<String, Object> updatedSellerMargin(List<SellerMarginInput> sellerMarginInputs) {
		try {
			if (sellerMarginInputs == null || sellerMarginInputs.isEmpty()) {
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}


			Integer petrolPumpId = sellerMarginInputs.get(0).getPetrolPumpId();


			List<SellerMargin> existingMargins = sellerMarginRepository.findByPetrolPumpId(petrolPumpId);
			Map<String, SellerMargin> existingMap = existingMargins.stream()
					.collect(Collectors.toMap(SellerMargin::getFuelType, sm -> sm));

			List<SellerMargin> updateSellerMargin = new ArrayList<>();

			for (SellerMarginInput input : sellerMarginInputs) {
				SellerMargin margin = existingMap.get(input.getFuelType());
				if (margin != null) {
					margin.setNumber(input.getNumber());
					updateSellerMargin.add(margin);
				} else {
					SellerMargin newMargin = new SellerMargin();
					newMargin.setFuelType(input.getFuelType());
					newMargin.setNumber(input.getNumber());
					newMargin.setPetrolPumpId(input.getPetrolPumpId());
					updateSellerMargin.add(newMargin);
				}
			}

			sellerMarginRepository.saveAll(updateSellerMargin);

			return Map.of(
					EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS,
					EfuelConstants.MESSAGE, "Sales margin has been successfully updated."
			);
		} catch (Exception e) {
			log.error("Error on updating seller margin: {}", e.getMessage());
			throw new RuntimeException("Failed to update seller margin");
		}
	}

	@Override
	@Transactional(rollbackOn = Exception.class)
	public boolean updateDropdownValue(String key, String oldValue, String newValue, Integer pumpId) {
		switch (key) {
			case "product_category" -> {
				nonFuelStockRepository.updateProductCategory(pumpId, oldValue.replace("#true", ""), newValue.replace("#true", ""));
				productsDetailsRepository.updateProductCategory(pumpId, oldValue, newValue.concat("#true"));
			}
			case "product_type" -> {
				nonFuelStockRepository.updateProductType(pumpId, oldValue.replace("#true", ""), newValue.replace("#true", ""));
				productsDetailsRepository.updateProductType(pumpId, oldValue, newValue.concat("#true"));
			}
			case "product_name" -> {
				nonFuelStockRepository.updateProductName(pumpId, oldValue.replace("#true", ""), newValue.replace("#true", ""));
				productsDetailsRepository.updateProductName(pumpId, oldValue, newValue.concat("#true"));
			}
			default -> throw new IllegalArgumentException("Invalid dropdown key: " + key);
		}

		Optional<PetrolPumpDropDown> dropDownOpt =
				petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, pumpId);

		System.err.println("Updating dropdown value: key=" + key + ", oldValue=" + oldValue + ", newValue=" + newValue + ", pumpId=" + pumpId);
		System.err.println(dropDownOpt.get());

		if (dropDownOpt.isPresent()) {
			PetrolPumpDropDown dropdown = dropDownOpt.get();
			String[] values = dropdown.getValue().split(",");
            System.err.println(Arrays.stream(values).toList());
			List<String> updatedValues = new ArrayList<>();

			boolean found = false;
			for (String val : values) {
				if (val.trim().equalsIgnoreCase(oldValue.trim())) {
					updatedValues.add(newValue.trim().concat("#true"));
					found = true;
				} else {
					updatedValues.add(val.trim());
				}
			}

			if (!found) return false;

			dropdown.setValue(String.join(",", updatedValues));
			petrolPumpDropDownRepository.save(dropdown);
			return true;
		}
		return false;
	}

	@Override
	@Transactional(rollbackOn = Exception.class)
	public boolean deleteDropdownValue(String key, String value, Integer pumpId) {
		try {
			Optional<PetrolPumpDropDown> dropDownOpt =
					petrolPumpDropDownRepository.findByKeyAndPetrolPumpId(key, pumpId);
			if (dropDownOpt.isPresent()) {
				PetrolPumpDropDown dropdown = dropDownOpt.get();
				String[] values = dropdown.getValue().split(",");
				List<String> updatedValues = new ArrayList<>();
				boolean found = false;
				String baseValue = value.trim().toLowerCase();
				for (String val : values) {
					String cleanVal = val.trim();
					String cleanBase = cleanVal.split("#")[0].toLowerCase();
					if (!cleanBase.equals(baseValue)) {
						updatedValues.add(cleanVal);
					} else {
						found = true;
					}
				}
				if (!found) return false;

				dropdown.setValue(String.join(",", updatedValues));
				petrolPumpDropDownRepository.save(dropdown);

				switch (key.toLowerCase()) {
					case "product_category" -> {
						productsDetailsRepository.deleteByProductCategoryAndPetrolPumpId(value.concat("#true"), pumpId);
					}
					case "product_type" -> {
						productsDetailsRepository.deleteByProductTypeAndPetrolPumpId(value.concat("#true"), pumpId);
					}
					case "product_name" -> {
						productsDetailsRepository.deleteByProductNameAndPetrolPumpId(value.concat("#true"), pumpId);
					}
					default -> throw new IllegalArgumentException("Invalid dropdown key: " + key);
				}
				return true;
			}
			return false;
		} catch (Exception e) {
			return false;
		}
	}

	public List<FuelPriceResponse> getFuelTypesAndPricesByPump(Integer petrolPumpId) {
		return fuelDetailsTableRepository.findFuelTypesAndPricesByPetrolPumpId(petrolPumpId);
	}

	@Override
	public List<AttendantListResponse> getCustomerAttendantsByPumpId(Integer petrolPumpId) {
		return userRepository.findAttendantsByPumpId(petrolPumpId);
	}

	@Override
	public List<AttendantListResponse> getManagerByPumpId(Integer petrolPumpId) {
		return userRepository.findManagersByPumpId(petrolPumpId);	}


//	@Transactional(rollbackOn = Exception.class)
//	public String processExcelUpload(MultipartFile file) throws Exception {
//		Workbook workbook = WorkbookFactory.create(file.getInputStream());
//
//		// Build dispensing unit → nozzle number → nozzle ID map
//		Map<String, Map<Integer, Integer>> unitToNozzleMap = new HashMap<>();
//		for (Nozzle nozzle : nozzleRepository.findAllWithUnit()) {
//			String unitKey = nozzle.getDispensingUnit().getUnitSerialNo().trim().toUpperCase();
//			unitToNozzleMap.computeIfAbsent(unitKey, k -> new HashMap<>())
//					.put(nozzle.getNozzleNumber(), nozzle.getId());
//		}
//
//		// ---------------- Sheet 1: Sales ----------------
//		Sheet salesSheet = workbook.getSheetAt(0);
//		Map<String, List<NozzleReading>> fuelSalesMap = new HashMap<>();
//		Integer petrolPumpId = null;
//		double totalAmount = 0.0;
//
//		for (Row row : salesSheet) {
//			if (row.getRowNum() == 0) continue;
//
//			petrolPumpId = (int) row.getCell(0).getNumericCellValue();
//
//			// Each sales row → its own date
//			String saleDateTime = getCellDateTime(row.getCell(1), "dd-MM-yyyy HH:mm");
//
//			String unit = row.getCell(2).getStringCellValue().trim().toUpperCase();
//			Map<Integer, Integer> nozzleMap = unitToNozzleMap.get(unit);
//			if (nozzleMap == null) throw new IllegalArgumentException("Unknown dispensing unit: " + unit);
//
//			for (int i = 0; i < 2; i++) {
//				int base = (i == 0) ? 3 : 7;
//
//				String nozzleStr = getCellValueAsString(row.getCell(base)).trim();
//				Integer nozzleNumber = Integer.parseInt(nozzleStr);
//				Integer nozzleId = nozzleMap.get(nozzleNumber);
//				if (nozzleId == null) throw new IllegalArgumentException("Invalid nozzle " + nozzleNumber + " for unit " + unit);
//
//				double openingReading = parseDoubleCell(row.getCell(base + 1));
//				double closingReading = parseDoubleCell(row.getCell(base + 2));
//				double saleAmount = parseDoubleCell(row.getCell(base + 3));
//
//				NozzleReading reading = NozzleReading.builder()
//						.nozzleId(nozzleId)
//						.openingReading(openingReading)
//						.closingReading(closingReading)
//						.saleVolume(closingReading - openingReading)
//						.saleAmount(saleAmount)
//						.date(saleDateTime) // ✅ unique per row
//						.build();
//
//				fuelSalesMap.computeIfAbsent(unit, k -> new ArrayList<>()).add(reading);
//				totalAmount += saleAmount;
//			}
//		}
//
//		// ---------------- Sheet 2: Payments ----------------
//		Sheet paymentSheet = workbook.getSheetAt(1);
//		List<SalesPayment> payments = new ArrayList<>();
//		for (Row row : paymentSheet) {
//			if (row.getRowNum() == 0) continue;
//
//			String paymentDateTime = getCellDateTime(row.getCell(5), "dd-MM-yyyy HH:mm");
//
//			payments.add(SalesPayment.builder()
//					.petrolPumpId((int) row.getCell(0).getNumericCellValue())
//					.paymentType(row.getCell(1).getStringCellValue())
//					.carryForward(parseDoubleCell(row.getCell(2)))
//					.amount(parseDoubleCell(row.getCell(3)))
//					.utrNo(row.getCell(4).getStringCellValue())
//					.date(paymentDateTime)
//					.build());
//		}
//
//		// ---------------- Sheet 3: Stock Volumes ----------------
//		Sheet stockSheet = workbook.getSheetAt(2);
//		for (Row row : stockSheet) {
//			if (row.getRowNum() == 0) continue;
//			String fuelType = row.getCell(1).getStringCellValue();
//
//			for (int i = 0; i < 2; i++) {
//				int tankCol = 2 + i * 2;
//				if (row.getCell(tankCol) == null || row.getCell(tankCol + 1) == null) continue;
//
//				String tankStr = getCellValueAsString(row.getCell(tankCol)).trim();
//				Integer tankNumber = Integer.parseInt(tankStr.replaceAll("[^0-9]", ""));
//				Double volume = parseDoubleCell(row.getCell(tankCol + 1));
//
//				List<Integer> fuelStockIds = fuelStockRepository.findFuelStockIds(petrolPumpId, fuelType, tankNumber);
//				for (Integer stockId : fuelStockIds) {
//					fuelStockLogRepository.save(FuelStockLog.builder()
//							.fuelStockId(stockId)
//							.tankNumber(tankNumber)
//							.currentStock(volume)
//							.date(LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss")))
//							.build());
//
//					FuelStock stock = fuelStockRepository.findById(stockId).orElseThrow();
//					stock.setCurrentStock(volume);
//					fuelStockRepository.save(stock);
//				}
//			}
//		}
//
//		// ---------------- Sheet 4: Summary ----------------
//		Sheet summarySheet = workbook.getSheetAt(3);
//		for (int i = 1; i <= summarySheet.getLastRowNum(); i++) {
//			Row summaryRow = summarySheet.getRow(i);
//			if (summaryRow == null) continue;
//
//			double closingBalance = parseDoubleCell(summaryRow.getCell(2));
//
//			String summaryDateTimeNoSeconds = getCellDateTime(summaryRow.getCell(1), "dd-MM-yyyy HH:mm");
//			String summaryDateTimeWithSeconds = getCellDateTime(summaryRow.getCell(1), "dd-MM-yyyy HH:mm:ss");
//
//			SaleCalculation calc = new SaleCalculation();
//			calc.setPetrolPumpId(petrolPumpId);
//			calc.setOpeningBalance(0.0);
//			calc.setClosingBalance(closingBalance);
//			calc.setStoredDate(summaryDateTimeNoSeconds); // ✅ without seconds
//			calc.setIsActive(EfuelConstants.STATUS_ACTIVE);
//			calc.setStatus(EfuelConstants.APPROVED);
//			calc.setManagerId(null);
//			saleCalculationRepository.save(calc);
//
//			for (Map.Entry<String, List<NozzleReading>> entry : fuelSalesMap.entrySet()) {
//				FuelSale sale = new FuelSale();
//				sale.setDispensingUnit(entry.getKey());
//				sale.setPetrolPumpId(petrolPumpId);
//				sale.setDate(summaryDateTimeWithSeconds); // ✅ with seconds
//				sale.setSalesCalculationId(calc.getId());
//				fuelSaleRepository.save(sale);
//
//				for (NozzleReading reading : entry.getValue()) {
//					reading.setFuelSaleId(sale.getId());
//					reading.setSalesCalculationId(calc.getId());
//					// ✅ keep its original saleDateTime (row wise)
//				}
//				nozzleReadingRepository.saveAll(entry.getValue());
//			}
//
//			for (SalesPayment payment : payments) {
//				payment.setSalesCalculationId(calc.getId());
//
//				// ✅ keep its original paymentDateTime (row wise)
//			}
//			salesPaymentRepository.saveAll(payments);
//		}
//
//		return "Sales calculation uploaded successfully.";
//	}

//    @Transactional(rollbackOn = Exception.class)
//    public String processExcelUpload(MultipartFile file) throws Exception {
//        Workbook workbook = WorkbookFactory.create(file.getInputStream());
//        DataFormatter formatter = new DataFormatter();
//
//        // ----------- Build Unit → Nozzle Number → Nozzle ID map ------------
//        Map<String, Map<Integer, Integer>> unitToNozzleMap = new HashMap<>();
//        for (Nozzle nozzle : nozzleRepository.findAllWithUnit()) {
//            String unitKey = nozzle.getDispensingUnit().getUnitSerialNo().trim().toUpperCase();
//            unitToNozzleMap.computeIfAbsent(unitKey, k -> new HashMap<>())
//                    .put(nozzle.getNozzleNumber(), nozzle.getId());
//        }
//
//        System.err.println(unitToNozzleMap);
//
//        // ---------------- Sheet 1: Sales ----------------
//        Sheet salesSheet = workbook.getSheetAt(0);
//        Map<String, List<NozzleReading>> fuelSalesMap = new HashMap<>();
//        Integer petrolPumpId = null;
//        double totalAmount = 0.0;
//
//        for (Row row : salesSheet) {
//            if (row.getRowNum() == 0) continue;
//
//            // --- Admin Email → PetrolPumpId ---
//            String adminEmail = formatter.formatCellValue(row.getCell(0)).trim();
//            petrolPumpId = petrolPumpRepository.findByAdminEmail(adminEmail)
//                    .map(PetrolPump::getId)
//                    .orElseThrow(() -> new IllegalArgumentException("Invalid admin email: " + adminEmail));
//
//            // --- Sale date ---
//            String saleDateTime = getCellDateTime(row.getCell(1), "dd-MM-yyyy HH:mm");
//
//            // --- Dispensing Unit ---
//            String unit = formatter.formatCellValue(row.getCell(2)).trim().toUpperCase();
//            Map<Integer, Integer> nozzleMap = unitToNozzleMap.get(unit);
//            if (nozzleMap == null) throw new IllegalArgumentException("Unknown dispensing unit: " + unit);
//
//            // --- Dynamic nozzle reading parsing ---
//            int colIndex = 3; // starts after unit column
//            while (colIndex + 3 < row.getLastCellNum()) {
//                if (row.getCell(colIndex) == null || formatter.formatCellValue(row.getCell(colIndex)).isEmpty())
//                    break; // no more nozzles
//
//                String nozzleStr = formatter.formatCellValue(row.getCell(colIndex)).trim();
//                Integer nozzleNumber = Integer.parseInt(nozzleStr);
//                Integer nozzleId = nozzleMap.get(nozzleNumber);
//                if (nozzleId == null)
//                    throw new IllegalArgumentException("Invalid nozzle " + nozzleNumber + " for unit " + unit);
//
//                double openingReading = parseDoubleCell(row.getCell(colIndex + 1));
//                double closingReading = parseDoubleCell(row.getCell(colIndex + 2));
//                double saleAmount = parseDoubleCell(row.getCell(colIndex + 3));
//
//                NozzleReading reading = NozzleReading.builder()
//                        .nozzleId(nozzleId)
//                        .openingReading(openingReading)
//                        .closingReading(closingReading)
//                        .saleVolume(closingReading - openingReading)
//                        .saleAmount(saleAmount)
//                        .date(saleDateTime)
//                        .build();
//
//                fuelSalesMap.computeIfAbsent(unit, k -> new ArrayList<>()).add(reading);
//                totalAmount += saleAmount;
//
//                colIndex += 4; // move to next nozzle set
//            }
//        }
//
//        // ---------------- Sheet 2: Payments ----------------
//        Sheet paymentSheet = workbook.getSheetAt(1);
//        List<SalesPayment> payments = new ArrayList<>();
//        for (Row row : paymentSheet) {
//            if (row.getRowNum() == 0) continue;
//
//            String adminEmail = formatter.formatCellValue(row.getCell(0)).trim();
//            Integer paymentPumpId = petrolPumpRepository.findByAdminEmail(adminEmail)
//                    .map(PetrolPump::getId)
//                    .orElseThrow(() -> new IllegalArgumentException("Invalid admin email in payment sheet: " + adminEmail));
//
//            String paymentDateTime = getCellDateTime(row.getCell(5), "dd-MM-yyyy HH:mm");
//
//            payments.add(SalesPayment.builder()
//                    .petrolPumpId(paymentPumpId)
//                    .paymentType(formatter.formatCellValue(row.getCell(1)))
//                    .carryForward(parseDoubleCell(row.getCell(2)))
//                    .amount(parseDoubleCell(row.getCell(3)))
//                    .utrNo(formatter.formatCellValue(row.getCell(4)))
//                    .date(paymentDateTime)
//                    .build());
//        }
//
//        // ---------------- Sheet 3: Stock Volumes ----------------
//        Sheet stockSheet = workbook.getSheetAt(2);
//        for (Row row : stockSheet) {
//            if (row.getRowNum() == 0) continue;
//
//            String adminEmail = formatter.formatCellValue(row.getCell(0)).trim();
//            Integer stockPumpId = petrolPumpRepository.findByAdminEmail(adminEmail)
//                    .map(PetrolPump::getId)
//                    .orElseThrow(() -> new IllegalArgumentException("Invalid admin email in stock sheet: " + adminEmail));
//
//            String fuelType = formatter.formatCellValue(row.getCell(1));
//
//            for (int i = 0; i < 2; i++) {
//                int tankCol = 2 + i * 2;
//                if (row.getCell(tankCol) == null || row.getCell(tankCol + 1) == null) continue;
//
//                String tankStr = formatter.formatCellValue(row.getCell(tankCol)).trim();
//                Integer tankNumber = Integer.parseInt(tankStr.replaceAll("[^0-9]", ""));
//                Double volume = parseDoubleCell(row.getCell(tankCol + 1));
//                String date =formatter.formatCellValue(row.getCell(4));
//                System.err.println("Date is: "+date);
//
//                List<Integer> fuelStockIds = fuelStockRepository.findFuelStockIds(stockPumpId, fuelType, tankNumber);
//                for (Integer stockId : fuelStockIds) {
//                    fuelStockLogRepository.save(FuelStockLog.builder()
//                            .fuelStockId(stockId)
//                            .tankNumber(tankNumber)
//                            .currentStock(volume)
//                            .date(date)
//                            .build());
//
//                    FuelStock stock = fuelStockRepository.findById(stockId).orElseThrow();
//                    stock.setCurrentStock(volume);
//                    fuelStockRepository.save(stock);
//                }
//            }
//        }
//
//        // ---------------- Sheet 4: Summary ----------------
//        Sheet summarySheet = workbook.getSheetAt(3);
//        for (int i = 1; i <= summarySheet.getLastRowNum(); i++) {
//            Row summaryRow = summarySheet.getRow(i);
//            if (summaryRow == null) continue;
//
//            String adminEmail = formatter.formatCellValue(summaryRow.getCell(0)).trim();
//            Integer summaryPumpId = petrolPumpRepository.findByAdminEmail(adminEmail)
//                    .map(PetrolPump::getId)
//                    .orElseThrow(() -> new IllegalArgumentException("Invalid admin email in summary sheet: " + adminEmail));
//
//            double closingBalance = parseDoubleCell(summaryRow.getCell(2));
//            double openingBalance=parseDoubleCell(summaryRow.getCell(3));
//            String summaryDateTimeNoSeconds = getCellDateTime(summaryRow.getCell(1), "dd-MM-yyyy HH:mm");
//            String summaryDateTimeWithSeconds = getCellDateTime(summaryRow.getCell(1), "dd-MM-yyyy HH:mm:ss");
//
//            SaleCalculation calc = new SaleCalculation();
//            calc.setPetrolPumpId(summaryPumpId);
//            calc.setOpeningBalance(openingBalance);
//            calc.setClosingBalance(closingBalance);
//            calc.setStoredDate(summaryDateTimeNoSeconds);
//            calc.setIsActive(EfuelConstants.STATUS_ACTIVE);
//            calc.setStatus(EfuelConstants.APPROVED);
//            calc.setManagerId(null);
//            saleCalculationRepository.save(calc);
//
//            for (Map.Entry<String, List<NozzleReading>> entry : fuelSalesMap.entrySet()) {
//                FuelSale sale = new FuelSale();
//                sale.setDispensingUnit(entry.getKey());
//                sale.setPetrolPumpId(summaryPumpId);
//                sale.setDate(summaryDateTimeWithSeconds);
//                sale.setSalesCalculationId(calc.getId());
//                fuelSaleRepository.save(sale);
//
//                for (NozzleReading reading : entry.getValue()) {
//                    reading.setFuelSaleId(sale.getId());
//                    reading.setSalesCalculationId(calc.getId());
//                }
//                nozzleReadingRepository.saveAll(entry.getValue());
//            }
//
//            for (SalesPayment payment : payments) {
//                payment.setSalesCalculationId(calc.getId());
//            }
//            salesPaymentRepository.saveAll(payments);
//        }
//
//        return "Sales calculation uploaded successfully.";
//    }
//



    @Transactional(rollbackOn = Exception.class)
    public String processExcelUpload(MultipartFile file, Integer petrolPumpId) throws Exception {

        // --- Build Dispensing Unit → Nozzle Number → Nozzle ID map ---
        Map<String, Map<Integer, Integer>> unitToNozzleMap = new HashMap<>();
        for (Nozzle nozzle : nozzleRepository.findAllByPetrolPumpId(petrolPumpId)) {
            if (nozzle.getDispensingUnit() == null) continue;
            String unitKey = normalizeUnit(nozzle.getDispensingUnit().getUnitSerialNo());
            unitToNozzleMap.computeIfAbsent(unitKey, k -> new HashMap<>())
                    .put(nozzle.getNozzleNumber(), nozzle.getId());
        }

        System.err.println("unitToNozzleMap: " + unitToNozzleMap);

        Workbook workbook = WorkbookFactory.create(file.getInputStream());
        DataFormatter formatter = new DataFormatter();

        /** Sheet 0 Nozzle rading **/

        Sheet sheet = workbook.getSheetAt(0);
        List<NozzleReading> readings = new ArrayList<>();

        for (Row row : sheet) {
            if (row.getRowNum() == 0) continue; // skip header

            String dateStr = formatter.formatCellValue(row.getCell(0)).trim();
            if (dateStr.isEmpty()) continue;
            // Read date from Excel
            String excelDate = getCellDateTime(row.getCell(0), "dd-MM-yyyy");
            if (excelDate == null || excelDate.isEmpty()) continue;

            // Append current time (HH:mm)
            LocalDate localDate = LocalDate.parse(excelDate, DateTimeFormatter.ofPattern("dd-MM-yyyy"));
            LocalTime currentTime = LocalTime.now(); // current time
            LocalDateTime dateTime = LocalDateTime.of(localDate, currentTime);
            String saleDate = dateTime.format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"));

            // Traverse all columns of this row
            for (int col = 3; col < row.getLastCellNum(); col++) {
                String value = formatter.formatCellValue(row.getCell(col)).trim();

                // Identify a Dispensing Unit cell (like "21100107", "M2336304", etc.)
                if (isDispensingUnit(value, unitToNozzleMap)) {
                    String unit = normalizeUnit(value);
                    int nozzleCol = col + 1;

                    FormulaEvaluator evaluator = workbook.getCreationHelper().createFormulaEvaluator();

                    // process nozzle blocks under this unit until next unit header
                    while (nozzleCol + 6 < row.getLastCellNum()) {
                        String nozzleStr = formatter.formatCellValue(row.getCell(nozzleCol)).trim();
                        if (nozzleStr.isEmpty() || isDispensingUnit(nozzleStr, unitToNozzleMap)) {
                            // reached next unit header
                            break;
                        }

                        Integer nozzleNumber = safeParseInt(nozzleStr);
                        System.err.println("nozzleNumber"+ nozzleNumber);
                        if (nozzleNumber == null) {
                            System.err.println("Inside if block of nozzleNumber");
                            nozzleCol++;
                            continue;
                        }

                        double opening = parseDoubleCellSafe(row.getCell(nozzleCol + 1), evaluator);
                        double closing = parseDoubleCellSafe(row.getCell(nozzleCol + 2), evaluator);
                        double saleVolume = parseDoubleCellSafe(row.getCell(nozzleCol + 3), evaluator);
                        double saleAmount = parseDoubleCellSafe(row.getCell(nozzleCol + 6), evaluator);
                        Map<Integer, Integer> nozzleMap = unitToNozzleMap.get(unit);
                        if (nozzleMap == null || !nozzleMap.containsKey(nozzleNumber)) {
                            nozzleCol += 7;
                            continue;
                        }
                        Integer nozzleId = nozzleMap.get(nozzleNumber);

                        NozzleReading reading = NozzleReading.builder()
                                .nozzleId(nozzleId)
                                .openingReading(opening)
                                .closingReading(closing)
                                .saleVolume(saleVolume)
                                .saleAmount(saleAmount)
                                .date(saleDate)
                                .build();

                        readings.add(reading);

                        System.err.println("✅ Row " + row.getRowNum() +
                                " | Unit=" + unit +
                                " | Nozzle=" + nozzleNumber +
                                " | Open=" + opening +
                                " | Close=" + closing +
                                " | SaleVol=" + saleVolume +
                                " | SaleAmt=" + saleAmount);

                        nozzleCol += 7; // move to next nozzle of same unit
                    }
                    col = nozzleCol - 1; // jump to next unit
                }
            }
        }

        System.err.println("total readings: " + readings.size());
        System.err.println("readings: " + readings);

        /** Sheet 2 Payment sheet **/

        Sheet paymentSheet = workbook.getSheetAt(2);
        List<SalesPayment> payments = new ArrayList<>();
        for (Row row : paymentSheet) {
            if (row.getRowNum() == 0) continue;
            String paymentDateTime = getCellDateTime(row.getCell(0), "dd-MM-yyyy HH:mm");
            if (paymentDateTime == null || paymentDateTime.isEmpty()) continue;
            payments.add(SalesPayment.builder()
                    .petrolPumpId(petrolPumpId)
                    .paymentType(formatter.formatCellValue(row.getCell(1)))
                    .carryForward(parseDoubleCell(row.getCell(4)))
                    .amount(parseDoubleCell(row.getCell(2)))
                    .utrNo(formatter.formatCellValue(row.getCell(3)))
                    .date(paymentDateTime)
                    .build());
        }
        System.err.println("payments: " + payments);

        /** Sheet 1 **/
        Sheet openingClosingBalanceSheet = workbook.getSheetAt(1);
        for (int i = 1; i <= openingClosingBalanceSheet.getLastRowNum(); i++) {
            Row summaryRow = openingClosingBalanceSheet.getRow(i);
            if (summaryRow == null) continue;

            double openingBalance = parseDoubleCell(summaryRow.getCell(1));
            double closingBalance = parseDoubleCell(summaryRow.getCell(2));
            String summaryDateTimeNoSeconds = getCellDateTime(summaryRow.getCell(0), "dd-MM-yyyy HH:mm");
            String mobile = formatter.formatCellValue(summaryRow.getCell(3)).trim();
            Optional<User> managerOrAdmin = userRepository.findByMobile(mobile);
            SaleCalculation calc = new SaleCalculation();
            calc.setPetrolPumpId(petrolPumpId);
            calc.setOpeningBalance(openingBalance);
            calc.setClosingBalance(closingBalance);
            calc.setStoredDate(summaryDateTimeNoSeconds);
            calc.setIsActive(EfuelConstants.STATUS_ACTIVE);
            calc.setStatus(EfuelConstants.APPROVED);
            if (managerOrAdmin.isPresent()){
                calc.setManagerId(managerOrAdmin.get().getId());
            }else {
                calc.setManagerId(null);
            }
            System.err.println("SaleCalculation:- "+calc);
            saleCalculationRepository.save(calc);

            for (Map.Entry<String, Map<Integer, Integer>> entry : unitToNozzleMap.entrySet()) {
                FuelSale sale = new FuelSale();
                sale.setDispensingUnit(entry.getKey());
                sale.setPetrolPumpId(petrolPumpId);
                sale.setDate(summaryDateTimeNoSeconds);
                sale.setSalesCalculationId(calc.getId());
                fuelSaleRepository.save(sale);

                System.err.println("FuelSale:- "+sale);

                for (NozzleReading reading : readings) {
                    reading.setFuelSaleId(sale.getId());
                    reading.setSalesCalculationId(calc.getId());
                }
            }

            if (payments.isEmpty()) continue;
            for (SalesPayment payment : payments) {
                payment.setSalesCalculationId(calc.getId());
            }
        }

        /** Sheet 3**/
        Sheet stockSheet = workbook.getSheetAt(3);
        for (Row row : stockSheet) {
            if (row.getRowNum() == 0) continue;

            String date = getCellDateTime(row.getCell(0), "dd-MM-yyyy HH:mm");
            String fuelType = formatter.formatCellValue(row.getCell(1));
            Integer tankNo = Integer.valueOf(formatter.formatCellValue(row.getCell(2)));
            Double closingVolume = parseDoubleCell(row.getCell(3));

            List<Integer> fuelStockIds = fuelStockRepository.findFuelStockIds(petrolPumpId, fuelType, tankNo);
            for (Integer stockId : fuelStockIds) {
                fuelStockLogRepository.save(FuelStockLog.builder()
                        .fuelStockId(stockId)
                        .tankNumber(tankNo)
                        .currentStock(closingVolume)
                        .date(date)
                        .build());
                FuelStock stock = fuelStockRepository.findById(stockId).orElseThrow();
                stock.setCurrentStock(closingVolume);
                fuelStockRepository.save(stock);
            }
        }

        if (!payments.isEmpty()) {
            salesPaymentRepository.saveAll(payments);
        }


        if (!readings.isEmpty()) {
            nozzleReadingRepository.saveAll(readings);
        }
        System.err.println("readings: " + readings);

        return "Nozzle readings uploaded successfully.";
    }


    private double parseDoubleCellSafe(Cell cell, FormulaEvaluator evaluator) {
        if (cell == null) return 0;
        try {
            CellValue evaluated = evaluator.evaluate(cell); // evaluates formula if exists
            if (evaluated != null) {
                switch (evaluated.getCellType()) {
                    case NUMERIC: return evaluated.getNumberValue();
                    case STRING:
                        String val = evaluated.getStringValue().trim().replaceAll(",", "");
                        return val.isEmpty() ? 0 : Double.parseDouble(val);
                    default: return 0;
                }
            } else {
                return 0;
            }
        } catch (Exception e) {
            return 0;
        }
    }



    private boolean isDispensingUnit(String value, Map<String, Map<Integer, Integer>> unitMap) {
        if (value == null || value.trim().isEmpty()) return false;
        String normalized = normalizeUnit(value);
        return unitMap.containsKey(normalized);
    }

    private String normalizeUnit(String unit) {
        return unit == null ? "" : unit.trim().toUpperCase();
    }

    private Integer safeParseInt(String str) {
        try {
            if (str == null || str.trim().isEmpty()) return null;
            String numOnly = str.replaceAll("[^0-9]", "");
            return numOnly.isEmpty() ? null : Integer.parseInt(numOnly);
        } catch (Exception e) {
            return null;
        }
    }


    private double parseDoubleCell(Cell cell, FormulaEvaluator evaluator) {
        if (cell == null) return 0;
        try {
            CellValue cellValue = evaluator.evaluate(cell); // evaluates formula
            switch (cellValue.getCellType()) {
                case NUMERIC:
                    return cellValue.getNumberValue();
                case STRING:
                    String val = cellValue.getStringValue().trim().replaceAll(",", "");
                    return val.isEmpty() ? 0.0 : Double.parseDouble(val);
                default:
                    return 0.0;
            }
        } catch (Exception e) {
            return 0.0;
        }
    }


//    private double parseDoubleCell(Cell cell) {
//        if (cell == null) return 0;
//        try {
//            String value = new DataFormatter().formatCellValue(cell).trim();
//            if (value.isEmpty() || !value.matches("-?\\d+(\\.\\d+)?")) return 0;
//            return Double.parseDouble(value);
//        } catch (Exception e) {
//            return 0;
//        }
//    }

    private String getCellDateTime(Cell cell, String format) {
        if (cell == null) return null;
        try {
            if (DateUtil.isCellDateFormatted(cell)) {
                return new SimpleDateFormat(format).format(cell.getDateCellValue());
            } else {
                String val = new DataFormatter().formatCellValue(cell).trim();
                if (val.isEmpty()) return null;
                LocalDate parsed = LocalDate.parse(val, DateTimeFormatter.ofPattern(format));
                return parsed.format(DateTimeFormatter.ofPattern(format));
            }
        } catch (Exception e) {
            return null;
        }
    }







//    @Transactional(rollbackOn = Exception.class)
//    public String processExcelUpload(MultipartFile file) throws Exception {
//        Workbook workbook = WorkbookFactory.create(file.getInputStream());
//        DataFormatter formatter = new DataFormatter();
//        Sheet sheet = workbook.getSheetAt(0); // e.g. "APRIL 25"
//
//        // ---------------- Build Unit → Nozzle Number → Nozzle ID map ----------------
//        Map<String, Map<String, Integer>> unitToNozzleMap = new HashMap<>();
//        for (Nozzle nozzle : nozzleRepository.findAllWithUnit()) {
//            String unitKey = nozzle.getDispensingUnit().getUnitSerialNo().trim().toUpperCase();
//            String nozzleKey = nozzle.getNozzleNumber().toString().trim().toUpperCase();
//            unitToNozzleMap
//                    .computeIfAbsent(unitKey, k -> new HashMap<>())
//                    .put(nozzleKey, nozzle.getId());
//        }
//
//        // ---------------- Read Header Row ----------------
//        Row headerRow = sheet.getRow(0);
//        if (headerRow == null) {
//            throw new IllegalArgumentException("Excel file missing header row.");
//        }
//
//        List<String> headers = new ArrayList<>();
//        for (Cell cell : headerRow) {
//            headers.add(formatter.formatCellValue(cell).trim());
//        }
//
//        // ---------------- Identify Dispensing Unit Columns (Flexible) ----------------
//        // We detect possible unit headers by checking for any column containing "Reading"
//        // and treating the nearest non-empty text before that as the unit header
//        Map<String, Integer> unitColStartIndex = new LinkedHashMap<>();
//
//        for (int i = 0; i < headers.size(); i++) {
//            String header = headers.get(i).toUpperCase();
//            if (header.contains("Opening") && header.contains("Reading")) {
//                // Look left until a non-empty header name (unit title)
//                for (int j = i - 1; j >= 0; j--) {
//                    String possibleUnit = headers.get(j);
//                    System.err.println("Possible unit header: " + possibleUnit + " at col " + j);
//                    if (!possibleUnit.isEmpty()) {
//                        unitColStartIndex.put(possibleUnit.trim().toUpperCase(), j);
//                        break;
//                    }
//                }
//            }
//        }
//
//        if (unitColStartIndex.isEmpty()) {
//            throw new IllegalArgumentException("No dispensing unit columns found in header.");
//        }
//
//        // ---------------- Process Data Rows ----------------
//        int totalRecords = 0;
//        for (int i = 1; i <= sheet.getLastRowNum(); i++) {
//            Row row = sheet.getRow(i);
//            if (row == null) continue;
//
//            String dateStr = formatter.formatCellValue(row.getCell(0)).trim();
//            if (dateStr.isEmpty()) continue;
//
//            String fuelType = formatter.formatCellValue(row.getCell(1)).trim();
//
//            // --- Loop through each detected unit block ---
//            for (Map.Entry<String, Integer> unitEntry : unitColStartIndex.entrySet()) {
//                String unitHeader = unitEntry.getKey();
//                int startCol = unitEntry.getValue();
//
//                // Try matching to a known unit serial number from DB
//                String unitKey = findMatchingUnit(unitHeader, unitToNozzleMap);
//                if (unitKey == null) continue; // skip if no match found
//
//                Map<String, Integer> nozzleMap = unitToNozzleMap.get(unitKey);
//                if (nozzleMap == null) continue;
//
//                // Iterate through all columns after the unit header
//                for (int col = startCol; col < headers.size(); col++) {
//                    String header = headers.get(col);
//
//                    if (header.toUpperCase().startsWith("OPENING")) {
//                        // Extract nozzle identifier (alphanumeric inside parentheses)
//                        String nozzleStr = header.replaceAll(".*\\(|\\).*", "").trim();
//                        if (nozzleStr.isEmpty()) continue;
//
//                        String nozzleKey = nozzleStr.toUpperCase();
//                        Integer nozzleId = nozzleMap.get(nozzleKey);
//                        if (nozzleId == null) continue;
//
//                        double openingReading = parseDoubleCell(row.getCell(col));
//                        double closingReading = parseDoubleCell(row.getCell(col + 1));
//                        double saleVolume = closingReading - openingReading;
//
//                        NozzleReading reading = NozzleReading.builder()
//                                .nozzleId(nozzleId)
//                                .openingReading(openingReading)
//                                .closingReading(closingReading)
//                                .saleVolume(saleVolume)
//                                .date(dateStr)
//                                .build();
//
//                        System.err.println("Nozzle Reading: " + reading) ;
//
//                        nozzleReadingRepository.save(reading);
//                        totalRecords++;
//                    }
//                }
//            }
//        }
//
//        return "✅ Nozzle readings uploaded successfully. Total records saved: " + totalRecords;
//    }

    /**
     * Finds the best match for a given unit header string against keys in the map.
     * Handles cases where Excel header may not exactly match unit serial number.
     */
//    private String findMatchingUnit(String header, Map<String, Map<String, Integer>> unitMap) {
//        String cleanHeader = header.replaceAll("[^A-Z0-9]", "").toUpperCase();
//        for (String key : unitMap.keySet()) {
//            String cleanKey = key.replaceAll("[^A-Z0-9]", "").toUpperCase();
//            if (cleanHeader.contains(cleanKey) || cleanKey.contains(cleanHeader)) {
//                return key;
//            }
//        }
//        return null;
//    }
//
//    private double parseDoubleCell(Cell cell) {
//        if (cell == null) return 0.0;
//        try {
//            return Double.parseDouble(new DataFormatter().formatCellValue(cell)
//                    .replace(",", "")
//                    .trim());
//        } catch (Exception e) {
//            return 0.0;
//        }
//    }



    // Helper for date/time parsing
//	private String getCellDateTime(Cell cell, String pattern) {
//		if (cell == null) return null;
//		if (cell.getCellType() == CellType.STRING) {
//			return cell.getStringCellValue().trim();
//		} else if (cell.getCellType() == CellType.NUMERIC && DateUtil.isCellDateFormatted(cell)) {
//			LocalDateTime dateTime = cell.getDateCellValue().toInstant()
//					.atZone(ZoneId.systemDefault())
//					.toLocalDateTime();
//			return dateTime.format(DateTimeFormatter.ofPattern(pattern));
//		}
//		return null;
//	}

	private double parseDoubleCell(Cell cell) {
		if (cell == null) return 0.0;
		if (cell.getCellType() == CellType.NUMERIC) return cell.getNumericCellValue();
		else if (cell.getCellType() == CellType.STRING) return Double.parseDouble(cell.getStringCellValue().trim());
		else return 0.0;
	}


//
//	@Transactional(rollbackOn = Exception.class)
//	public String processExcelUpload(MultipartFile file) throws Exception {
//		Workbook workbook = WorkbookFactory.create(file.getInputStream());
//
//		// Build dispensing unit → nozzle number → nozzle ID map
//		Map<String, Map<Integer, Integer>> unitToNozzleMap = new HashMap<>();
//		for (Nozzle nozzle : nozzleRepository.findAllWithUnit()) {
//			String unitKey = nozzle.getDispensingUnit().getUnitSerialNo().trim().toUpperCase();
//			unitToNozzleMap.computeIfAbsent(unitKey, k -> new HashMap<>())
//					.put(nozzle.getNozzleNumber(), nozzle.getId());
//		}
//
//		// Sheet 1: Sales
//		Sheet salesSheet = workbook.getSheetAt(0);
//		Map<String, List<NozzleReading>> fuelSalesMap = new HashMap<>();
//		Integer petrolPumpId = null;
//		String rawDateTime = null;
//		double totalAmount = 0.0;
//
//		for (Row row : salesSheet) {
//			if (row.getRowNum() == 0) continue;
//
//			petrolPumpId = (int) row.getCell(0).getNumericCellValue();
//
//			// Handle date cell safely
//			Cell dateCell = row.getCell(1);
//			if (dateCell == null) throw new IllegalArgumentException("Date is missing at row " + row.getRowNum());
//
//			if (dateCell.getCellType() == CellType.STRING) {
//				rawDateTime = dateCell.getStringCellValue().trim();
//			} else if (dateCell.getCellType() == CellType.NUMERIC && DateUtil.isCellDateFormatted(dateCell)) {
//				LocalDateTime dateTime = dateCell.getDateCellValue()
//						.toInstant()
//						.atZone(ZoneId.systemDefault())
//						.toLocalDateTime();
//				rawDateTime = dateTime.format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"));
//			} else {
//				throw new IllegalArgumentException("Invalid date format at row " + row.getRowNum());
//			}
//
//			String unit = row.getCell(2).getStringCellValue().trim().toUpperCase();
//			Map<Integer, Integer> nozzleMap = unitToNozzleMap.get(unit);
//			if (nozzleMap == null) throw new IllegalArgumentException("Unknown dispensing unit: " + unit);
//
//			for (int i = 0; i < 2; i++) {
//				int base = (i == 0) ? 3 : 7;
//
//				String nozzleStr = getCellValueAsString(row.getCell(base)).trim();
//				Integer nozzleNumber;
//				try { nozzleNumber = Integer.parseInt(nozzleStr); }
//				catch (NumberFormatException e) {
//					throw new IllegalArgumentException("Invalid nozzle number at row " + row.getRowNum() + ": " + nozzleStr);
//				}
//
//				Integer nozzleId = nozzleMap.get(nozzleNumber);
//				if (nozzleId == null) {
//					throw new IllegalArgumentException("Invalid nozzle number " + nozzleNumber + " for unit " + unit +
//							". Available: " + nozzleMap.keySet() + ". Check row " + row.getRowNum());
//				}
//
//				// Safe numeric parsing
//				double openingReading = parseDoubleCell(row.getCell(base + 1));
//				double closingReading = parseDoubleCell(row.getCell(base + 1));
//				double saleAmount = parseDoubleCell(row.getCell(base + 3));
//
//				NozzleReading reading = NozzleReading.builder()
//						.nozzleId(nozzleId)
//						.openingReading(openingReading)
//						.closingReading(closingReading)
//						.saleVolume(closingReading - openingReading)
//						.saleAmount(saleAmount)
//						.date(rawDateTime)
//						.build();
//
//				System.err.println(reading);
//
//				fuelSalesMap.computeIfAbsent(unit, k -> new ArrayList<>()).add(reading);
//				totalAmount += saleAmount;
//			}
//		}
//
//		// Sheet 2: Payments
//		Sheet paymentSheet = workbook.getSheetAt(1);
//		List<SalesPayment> payments = new ArrayList<>();
//		for (Row row : paymentSheet) {
//			if (row.getRowNum() == 0) continue;
//			payments.add(SalesPayment.builder()
//					.petrolPumpId((int) row.getCell(0).getNumericCellValue())
//					.paymentType(row.getCell(1).getStringCellValue())
//					.carryForward(parseDoubleCell(row.getCell(2)))
//					.amount(parseDoubleCell(row.getCell(3)))
//					.utrNo(row.getCell(4).getStringCellValue())
//					.build());
//		}
//
//		// Sheet 3: Stock Volumes
//		Sheet stockSheet = workbook.getSheetAt(2);
//		for (Row row : stockSheet) {
//			if (row.getRowNum() == 0) continue;
//			String fuelType = row.getCell(1).getStringCellValue();
//
//			for (int i = 0; i < 2; i++) {
//				int tankCol = 2 + i * 2;
//				if (row.getCell(tankCol) == null || row.getCell(tankCol + 1) == null) continue;
//
//				String tankStr = getCellValueAsString(row.getCell(tankCol)).trim();
//				Integer tankNumber = Integer.parseInt(tankStr.replaceAll("[^0-9]", ""));
//
//				Double volume = parseDoubleCell(row.getCell(tankCol + 1));
//
//				List<Integer> fuelStockIds = fuelStockRepository.findFuelStockIds(petrolPumpId, fuelType, tankNumber);
//				for (Integer stockId : fuelStockIds) {
//					fuelStockLogRepository.save(FuelStockLog.builder()
//							.fuelStockId(stockId)
//							.tankNumber(tankNumber)
//							.currentStock(volume)
//							.date(rawDateTime)
//							.build());
//
//					FuelStock stock = fuelStockRepository.findById(stockId).orElseThrow();
//					stock.setCurrentStock(volume);
//					fuelStockRepository.save(stock);
//				}
//			}
//		}
//
//		// Sheet 4: Summary
//		Sheet summarySheet = workbook.getSheetAt(3);
//
//		for (int i = 1; i <= summarySheet.getLastRowNum(); i++) {
//			Row summaryRow = summarySheet.getRow(i);
//			if (summaryRow == null) continue;
//
//			double closingBalance = parseDoubleCell(summaryRow.getCell(2));
//
////			boolean exists = saleCalculationRepository.existsByPetrolPumpIdAndStoredDate(petrolPumpId, rawDateTime);
////			if (exists) {
////				throw new IllegalArgumentException("Sales calculation already exists for date " + rawDateTime + " and pumpId " + petrolPumpId);
////			}
//			SaleCalculation calc = new SaleCalculation();
//			calc.setPetrolPumpId(petrolPumpId);
//			calc.setOpeningBalance(0.0);
//			calc.setClosingBalance(closingBalance);
//			calc.setStoredDate(rawDateTime);
//			calc.setIsActive(EfuelConstants.STATUS_ACTIVE);
//			calc.setStatus(EfuelConstants.APPROVED);
//			calc.setManagerId(null);
//
//			saleCalculationRepository.save(calc);
//
//			// Now link FuelSales, NozzleReadings, and Payments for this calc
//			for (Map.Entry<String, List<NozzleReading>> entry : fuelSalesMap.entrySet()) {
//				FuelSale sale = new FuelSale();
//				sale.setDispensingUnit(entry.getKey());
//				sale.setPetrolPumpId(petrolPumpId);
//				sale.setSalesCalculationId(calc.getId());
//				fuelSaleRepository.save(sale);
//
//				for (NozzleReading reading : entry.getValue()) {
//					reading.setFuelSaleId(sale.getId());
//					reading.setSalesCalculationId(calc.getId());
//					reading.setDate(rawDateTime);
//				}
//				nozzleReadingRepository.saveAll(entry.getValue());
//			}
//
//			for (SalesPayment payment : payments) {
//				payment.setSalesCalculationId(calc.getId());
//				payment.setDate(rawDateTime);
//			}
//			salesPaymentRepository.saveAll(payments);
//		}
//		return "Sales calculation uploaded successfully.";
//	}
//
//	// Helper: safely parse numeric cells
//	private double parseDoubleCell(Cell cell) {
//		if (cell == null) return 0.0;
//		if (cell.getCellType() == CellType.NUMERIC) return cell.getNumericCellValue();
//		else if (cell.getCellType() == CellType.STRING) return Double.parseDouble(cell.getStringCellValue().trim());
//		else return 0.0;
//	}


	public List<PetrolPumpExcelDto> parseExcel(MultipartFile file) {
		List<PetrolPumpExcelDto> list = new ArrayList<>();

		try (Workbook workbook = WorkbookFactory.create(file.getInputStream())) {
			Sheet sheet = workbook.getSheetAt(0);

			for (int i = 1; i <= sheet.getLastRowNum(); i++) {
				Row row = sheet.getRow(i);
				if (row == null)
					continue;

				PetrolPumpExcelDto dto = new PetrolPumpExcelDto();
				dto.setFullName(getCellValueAsString(row.getCell(0)));
				dto.setEmailId(getCellValueAsString(row.getCell(1)));
				dto.setMobile(getCellValueAsString(row.getCell(2)));
				dto.setPetrolPumpMobile(getCellValueAsString(row.getCell(3)));
				dto.setCompanyName(getCellValueAsString(row.getCell(4)));
				dto.setAddress(getCellValueAsString(row.getCell(5)));
				dto.setPassword(getCellValueAsString(row.getCell(5)));
				dto.setSubscriptionStartDate(getCellValueAsString(row.getCell(6)));
				dto.setSubscriptionEndDate(getCellValueAsString(row.getCell(7)));
				dto.setSubscriptionType(getCellValueAsString(row.getCell(8)));

				list.add(dto);
			}
		} catch (IOException e) {
			throw new RuntimeException("Failed to parse Excel file", e);
		}

		return list;
	}

    private String getCellValueAsString(Cell cell) {
        if (cell == null) return "";

        switch (cell.getCellType()) {
            case STRING:
                return cell.getStringCellValue().trim();
            case NUMERIC:
                if (DateUtil.isCellDateFormatted(cell)) {
                    // Format properly to dd-MM-yyyy
                    Date date = cell.getDateCellValue();
                    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
                    return date.toInstant()
                            .atZone(ZoneId.systemDefault())
                            .toLocalDate()
                            .format(formatter);
                }
                double numValue = cell.getNumericCellValue();
                if (numValue == (long) numValue) {
                    return String.valueOf((long) numValue);
                } else {
                    return String.valueOf(numValue);
                }
            case BOOLEAN:
                return String.valueOf(cell.getBooleanCellValue());
            case FORMULA:
                return cell.getCellFormula();
            default:
                return "";
        }
    }



}
