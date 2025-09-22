package com.efuel.controller;

import java.io.FileNotFoundException;
import java.io.IOException;
import java.net.URLConnection;
import java.nio.file.Files;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.concurrent.TimeUnit;
import java.util.stream.Collectors;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.FileHelper;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.input.ForceLogoutRequest;
import com.efuel.input.ResetPasswordInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.UserPetrolPumpIdResponse;
import com.efuel.service.StockService;
import com.efuel.service.UserService;
import com.efuel.util.EfuelUtil;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.InputStreamResource;
import org.springframework.core.io.Resource;
import org.springframework.http.*;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.web.bind.annotation.*;
import com.efuel.input.AuthRequest;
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
	private SubscriptionDetailsRepository subscriptionDetailsRepository;

	@Autowired
	private JwtUtil jwtUtil;

	private final RetrieveImageHelper retrieveImageHelper;
	private final UserService userService;
	private final NonFuelStockRepository nonFuelStockRepository;
	private final StockService stockService;
	private final PushNotificationService pushNotificationService;
	private final NotificationDetailsRepository notificationDetailsRepository;
	private final UserNoticeMappingRepository userNoticeMappingRepository;
    private final DensityRegisterNotificationSettingRepository densityRegisterNotificationSettingRepository;
    private final DensityDetailsRepository densityDetailsRepository;
    private final FileHelper fileHelper;


	@PostMapping("/login")
	public ResponseEntity<?> login(@RequestBody AuthRequest request) {
		try {
			if (!isValidLoginRequest(request)) {
				return ResponseEntity.badRequest()
						.body(Collections.singletonMap("message", "Email/Mobile and Password must not be empty."));
			}

			String emailOrMobile = normalizeEmailIfNeeded(request.getEmailOrMobile());

			UserPetrolPumpIdResponse userPumpResp = userRepository
					.findByEmailIdOrMobileWithPetrolPumpId(emailOrMobile)
					.orElse(null);

			if (userPumpResp == null) {
				return ResponseEntity.status(HttpStatus.NOT_FOUND)
						.body(Collections.singletonMap(EfuelConstants.MESSAGE, EfuelConstants.USER_NOT_FOUND));
			}

			User user = userPumpResp.getUser();
            System.err.println(user);

			authenticationManager.authenticate(
					new UsernamePasswordAuthenticationToken(emailOrMobile, request.getPassword())
			);

			// ✅ Check for device conflict (for all users including admin)
			ResponseEntity<?> deviceConflictResponse = handleDeviceConflict(request.getDeviceId(), user);
			if (deviceConflictResponse != null) {
				return deviceConflictResponse;
			}

			// ✅ Mark current user as logged in with this device
			user.setIsLogin(true);
			user.setDeviceId(request.getDeviceId());
			User saveUser = userRepository.save(user);

            System.err.println(saveUser);

			return ResponseEntity.ok(buildAuthResponse(saveUser, userPumpResp, emailOrMobile));

		} catch (BadCredentialsException ex) {
			return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
					.body(Collections.singletonMap(EfuelConstants.MESSAGE, "Incorrect password."));
		} catch (Exception ex) {
			ex.printStackTrace();
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap(EfuelConstants.MESSAGE, "Login failed "));
		}
	}


	private boolean isValidLoginRequest(AuthRequest request) {
		return request.getEmailOrMobile() != null && !request.getEmailOrMobile().trim().isEmpty()
				&& request.getPassword() != null && !request.getPassword().trim().isEmpty();
	}

	private String normalizeEmailIfNeeded(String emailOrMobile) {
		if (emailOrMobile.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {
			return emailOrMobile.toLowerCase();
		}
		return emailOrMobile;
	}

	private ResponseEntity<?> handleDeviceConflict(String requestDeviceId, User user) {
		if (Boolean.TRUE.equals(user.getIsLogin()) &&
				user.getDeviceId() != null &&
				requestDeviceId != null &&
				!requestDeviceId.equals(user.getDeviceId())) {

			AuthResponse response = new AuthResponse();
			response.setToken(null);
			response.setUserId(user.getId());
			response.setMessage("User already logged in on another device.");
			response.setEmail(user.getEmailId());
			response.setName(user.getFullName());
			response.setPetrolpumpId(null);
			response.setProfilePicture(null);
			response.setSubscriptionEndDate(null);
			response.setRole(user.getRole() != null ? user.getRole().getRoleName().name() : null);
			response.setIsSubscribed(user.getIsSubscribed());
			response.setIsFirstTimeLogin(user.getFirstTimeLogin());
			response.setMobileNumber(user.getMobile());
			response.setAlreadyLoggedInDeviceId(user.getDeviceId());
			response.setAnotherDeviceLoggedIn(true);
            response.setIsInitialSetupComplete(user.getIsInitialSetUp());
			return ResponseEntity.status(HttpStatus.CONFLICT).body(response);
		}
		return null;
	}



	private AuthResponse buildAuthResponse(User user, UserPetrolPumpIdResponse userPumpResp, String username) throws Exception {
		UserDetails userDetails = userDetailsService.loadUserByUsername(username);
		String token = jwtUtil.generateToken(userDetails);

		AuthResponse response = new AuthResponse();
		response.setToken(token);
		response.setEmail(user.getEmailId());
		response.setName(user.getFullName());
		response.setUserId(user.getId());
		response.setRole(user.getRole().getRoleName().name());
        response.setRoleId(user.getRole().getId());
		response.setPetrolpumpId(userPumpResp.getPetrolPumpId());
		response.setIsFirstTimeLogin(user.getFirstTimeLogin());
        response.setIsInitialSetupComplete(user.getIsInitialSetUp());
		response.setAlreadyLoggedInDeviceId(null);
		response.setAnotherDeviceLoggedIn(null);
		response.setIsSubscribed(user.getIsSubscribed());
		response.setSubscriptionEndDate(userPumpResp.getSubscriptionEndDate());
		response.setMobileNumber(user.getMobile());
		response.setMessage(EfuelConstants.LOGIN_SUCCESSFUL);
        response.setProfilePicture(user.getProfilePicture());
        return response;
	}



	@PostMapping("/forcelogout")
	public ResponseEntity<?> forceLogout(@RequestBody ForceLogoutRequest forceLogoutRequest) {
		try {
			// Fetch user and subscription info
			List<UserPetrolPumpIdResponse> userPumpList = userRepository
					.findAllByUserIdWithPetrolPumpAndSubscription(forceLogoutRequest.getUserId());

			if (userPumpList.isEmpty()) {
				throw new RuntimeException("User not found or no subscription");
			}

			UserPetrolPumpIdResponse userPumpResp = userPumpList.get(0);

			User user = userRepository.findById(forceLogoutRequest.getUserId())
					.orElseThrow(() -> new RuntimeException("User not found"));

			// Send force logout notification to old device
			String oldDeviceId = user.getDeviceId();
			if (oldDeviceId != null && !oldDeviceId.isEmpty()) {
				NotificationRequestNew notificationRequest = new NotificationRequestNew();
				notificationRequest.setTitle("Force Logout");
				notificationRequest.setBody("You have been logged out because you logged in from another device.");
				notificationRequest.setDeviceTokens(List.of(oldDeviceId));
				notificationRequest.setData(Map.of("action", "logout"));

				log.info("Sending force logout notification to old deviceId: {}", oldDeviceId);
				PushNotificationService.sendNotificationToMultipleDevices(notificationRequest);
			}

			// Update user with new device ID
			user.setDeviceId(forceLogoutRequest.getDeviceId());
			userRepository.save(user);

			// Create UserDetails manually to avoid querying DB again
			UserDetails userDetails = new org.springframework.security.core.userdetails.User(
					user.getEmailId() != null ? user.getEmailId() : user.getMobile(),
					user.getPassword(),
					List.of(new SimpleGrantedAuthority(
							user.getRole() != null ? user.getRole().getRoleName().name() : "USER"
					))
			);

			String token = jwtUtil.generateToken(userDetails);

			// Prepare response
			AuthResponse authResponse = new AuthResponse();
			authResponse.setToken(token);
			authResponse.setUserId(user.getId());
            authResponse.setRoleId(user.getRole().getId());
			authResponse.setMessage(EfuelConstants.LOGIN_SUCCESSFUL);
			authResponse.setEmail(user.getEmailId());
			authResponse.setName(user.getFullName());
			authResponse.setProfilePicture(user.getProfilePicture());
			authResponse.setSubscriptionEndDate(userPumpResp.getSubscriptionEndDate());
			authResponse.setRole(user.getRole() != null ? user.getRole().getRoleName().name() : null);
			authResponse.setIsSubscribed(user.getIsSubscribed());
			authResponse.setIsFirstTimeLogin(user.getFirstTimeLogin());
			authResponse.setMobileNumber(user.getMobile());
			authResponse.setPetrolpumpId(userPumpResp.getPetrolPumpId());
			authResponse.setAlreadyLoggedInDeviceId(null);
			authResponse.setAnotherDeviceLoggedIn(null);
            authResponse.setIsInitialSetupComplete(user.getIsInitialSetUp());
			return ResponseEntity.ok(authResponse);

		} catch (Exception ex) {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Collections.singletonMap(EfuelConstants.MESSAGE, "Logout failed: " + ex.getMessage()));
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
				return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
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
				return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
			else if (e.getMessage().equalsIgnoreCase("New password must be different from old password.")) {
				return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
			else {
				return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
			}
		}
	}

// TODO
//	@Scheduled(cron = "0 0 12 * * *")
//	public void expiryStockAlertNotification() {
//		List<NonFuelStock> nonFuelStocks = stockService.getExpiringStocksInNext10Days();
//
//		if (CollectionUtils.isEmpty(nonFuelStocks)){
//			System.err.println("No expiry details found");
//			return;
//		}
//		System.err.println(nonFuelStocks.size());
//		// Step 1: Group stocks by petrolPumpId
//		Map<Integer, List<NonFuelStock>> stockByPumpId = nonFuelStocks.stream()
//				.collect(Collectors.groupingBy(NonFuelStock::getPetrolPumpId));
//
//		// Step 2: Extract petrolPumpIds and fetch admin/manager users
//		Set<Integer> petrolPumpIds = stockByPumpId.keySet();
//		List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);
//
//		// Step 3: Fetch all employee-petrolPump mappings to avoid calling DB repeatedly
//		List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
//				adminManagerUsers.stream().map(User::getId).collect(Collectors.toSet())
//		);
//
//		// Map<employeeId, petrolPumpId>
//		Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
//				.collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));
//
//		// Step 4: Loop through each petrolPumpId and send notification
//		for (Map.Entry<Integer, List<NonFuelStock>> entry : stockByPumpId.entrySet()) {
//			Integer petrolPumpId = entry.getKey();
//			List<NonFuelStock> expiringStocks = entry.getValue();
//
//			// Filter users assigned to this petrol pump
//			List<User> usersForPump = adminManagerUsers.stream()
//					.filter(user -> petrolPumpId.equals(employeeToPumpMap.get(user.getId())))
//					.toList();
//
//			List<String> deviceTokens = usersForPump.stream()
//					.map(User::getDeviceId)
//					.filter(Objects::nonNull)
//					.distinct()
//					.collect(Collectors.toList());
//
//			if (deviceTokens.isEmpty()) continue;
//
//			// Prepare notification body
//			StringBuilder bodyBuilder = new StringBuilder("Expiring Products:\n");
//			for (NonFuelStock stock : expiringStocks) {
//				bodyBuilder.append("- ").append(stock.getProductName())
//						.append(" (Expires: ").append(stock.getExpiryDay()).append(")\n");
//			}
//			Map<String,String> data = Map.of(EfuelConstants.ACTION,"alert");
//			NotificationRequestNew notification = new NotificationRequestNew();
//			notification.setDeviceTokens(deviceTokens);
//			notification.setTitle("Non-Fuel Stock Expiry Alert");
//			notification.setBody(bodyBuilder.toString().trim());
//			notification.setData(data);
//			PushNotificationService.sendNotificationToMultipleDevices(notification);
//		}
//	}

	@Scheduled(cron = "0 0 8 * * *") // Runs every day at 12 PM
	public void expiryStockAlertNotification() {
		List<NonFuelStock> nonFuelStocks = stockService.getExpiringStocksInNext10Days();

		if (CollectionUtils.isEmpty(nonFuelStocks)) {
			System.err.println("No expiry details found");
			return;
		}

		// Step 1: Group stocks by petrolPumpId
		Map<Integer, List<NonFuelStock>> stockByPumpId = nonFuelStocks.stream()
				.collect(Collectors.groupingBy(NonFuelStock::getPetrolPumpId));

		// Step 2: Get admin/manager users for these pumps
		Set<Integer> petrolPumpIds = stockByPumpId.keySet();
		List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);

		// Step 3: Get mapping of user to petrol pump
		List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
				adminManagerUsers.stream().map(User::getId).collect(Collectors.toSet())
		);
		Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
				.collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));

		// Prepare to save all notifications and mappings in batch
		List<NotificationDetails> notificationsToSave = new ArrayList<>();
		Map<Integer, String> pumpIdToBodyMap = new HashMap<>();

		// Step 4: Create notification objects first
		for (Map.Entry<Integer, List<NonFuelStock>> entry : stockByPumpId.entrySet()) {
			Integer petrolPumpId = entry.getKey();
			List<NonFuelStock> expiringStocks = entry.getValue();

			// Construct body
			StringBuilder bodyBuilder = new StringBuilder("Expiring Products:\n");
			for (NonFuelStock stock : expiringStocks) {
				bodyBuilder.append("- ")
						.append(stock.getProductName())
						.append(" (Expires: ")
						.append(stock.getExpiryDay())
						.append(")\n");
			}

			NotificationDetails notification = new NotificationDetails();
			notification.setTitle("Non-Fuel Stock Expiry Alert");
			notification.setSubject(bodyBuilder.toString().trim());
			notification.setNotificationType("ExpiryAlert");
			notification.setStatus("Active");
			notification.setPetrolPumpId(petrolPumpId);
			notificationsToSave.add(notification);
			pumpIdToBodyMap.put(petrolPumpId, bodyBuilder.toString().trim());
		}

		// Save all notifications
		List<NotificationDetails> savedNotifications = notificationDetailsRepository.saveAll(notificationsToSave);

		// Map<PetrolPumpId, NotificationDetails>
		Map<Integer, NotificationDetails> pumpIdToNotificationMap = savedNotifications.stream()
				.collect(Collectors.toMap(NotificationDetails::getPetrolPumpId, n -> n));

		List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();

		// Loop again to build all UserNoticeMappings and send notifications
		for (Integer petrolPumpId : stockByPumpId.keySet()) {
			NotificationDetails notification = pumpIdToNotificationMap.get(petrolPumpId);

			// Get users assigned to this petrol pump
			List<User> usersForPump = adminManagerUsers.stream()
					.filter(user -> petrolPumpId.equals(employeeToPumpMap.get(user.getId())))
					.toList();

			if (usersForPump.isEmpty()) continue;

			// Prepare all user-notice mappings
			for (User user : usersForPump) {
				UserNoticeMapping mapping = new UserNoticeMapping();
				mapping.setReceiverId(user.getId());
				mapping.setSenderId(null);
				mapping.setIsRead(false);
				mapping.setNotificationId(notification.getId());
				userNoticMapingList.add(mapping);
			}

			// Send push notification (one per petrol pump, to all users)
			List<String> deviceTokens = usersForPump.stream()
					.map(User::getDeviceId)
					.filter(Objects::nonNull)
					.distinct()
					.collect(Collectors.toList());

			if (!deviceTokens.isEmpty()) {
				Map<String, String> data = Map.of(EfuelConstants.ACTION, "alert");
				NotificationRequestNew pushNotification = new NotificationRequestNew();
				pushNotification.setDeviceTokens(deviceTokens);
				pushNotification.setTitle(notification.getTitle());
				pushNotification.setBody(pumpIdToBodyMap.get(petrolPumpId));
				pushNotification.setData(data);
				PushNotificationService.sendNotificationToMultipleDevices(pushNotification);
			}
		}

		// Save all mappings in one batch
		userNoticeMappingRepository.saveAll(userNoticMapingList);
	}


// TODO
//	@Scheduled(cron = "0 0 6 * * *") // Example: Every day at 1 PM
//	public void lowFuelStockAlert() {
//		List<FuelStock> fuelStocks = stockService.getAllLowFuelStock();
//
//		if (CollectionUtils.isEmpty(fuelStocks)) {
//			System.err.println("No low fuel alert");
//			return;
//		}
//
//		// Step 1: Group stocks by petrolPumpId
//		Map<Integer, List<FuelStock>> stockByPumpId = fuelStocks.stream()
//				.collect(Collectors.groupingBy(FuelStock::getPetrolPumpId));
//
//		// Step 2: Fetch users (Admin/Manager) assigned to these petrol pumps
//		Set<Integer> petrolPumpIds = stockByPumpId.keySet();
//		List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);
//
//		// Step 3: Map employeeId -> petrolPumpId
//		List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
//				adminManagerUsers.stream().map(User::getId).collect(Collectors.toSet())
//		);
//
//		Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
//				.collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));
//
//		// Step 4: Send alert per pump
//		for (Map.Entry<Integer, List<FuelStock>> entry : stockByPumpId.entrySet()) {
//			Integer petrolPumpId = entry.getKey();
//			List<FuelStock> lowStocks = entry.getValue();
//
//			List<User> usersForPump = adminManagerUsers.stream()
//					.filter(user -> petrolPumpId.equals(employeeToPumpMap.get(user.getId())))
//					.toList();
//
//			List<String> deviceTokens = usersForPump.stream()
//					.map(User::getDeviceId)
//					.filter(Objects::nonNull)
//					.distinct()
//					.toList();
//
//			if (deviceTokens.isEmpty()) continue;
//
//			// Construct body
//			StringBuilder bodyBuilder = new StringBuilder("Low Fuel Alert:\n");
//			for (FuelStock stock : lowStocks) {
//				bodyBuilder.append("- ")
//						.append(stock.getFuelType())
//						.append(" (Current Stock: ")
//						.append(stock.getCurrentStock())
//						.append(" KL)\n");
//			}
//
//			NotificationRequestNew notification = new NotificationRequestNew();
//			notification.setDeviceTokens(deviceTokens);
//			notification.setTitle("Low Fuel Stock Alert");
//			notification.setBody(bodyBuilder.toString().trim());
//			notification.setData(Map.of(EfuelConstants.ACTION, "low_fuel_alert"));
//			PushNotificationService.sendNotificationToMultipleDevices(notification);
//		}
//	}

	@Scheduled(cron = "0 0 6 * * *") // Every day at 6 AM
	public void lowFuelStockAlert() {
		List<FuelStock> fuelStocks = stockService.getAllLowFuelStock();

		if (CollectionUtils.isEmpty(fuelStocks)) {
			System.err.println("No low fuel alert");
			return;
		}

		// Group stocks by petrolPumpId
		Map<Integer, List<FuelStock>> stockByPumpId = fuelStocks.stream()
				.collect(Collectors.groupingBy(FuelStock::getPetrolPumpId));

		Set<Integer> petrolPumpIds = stockByPumpId.keySet();

		List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);

		List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
				adminManagerUsers.stream().map(User::getId).collect(Collectors.toSet())
		);

		Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
				.collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));

		// Prepare bulk notifications
		List<NotificationDetails> notificationList = new ArrayList<>();
		Map<Integer, String> pumpIdToBodyMap = new HashMap<>();

		for (Map.Entry<Integer, List<FuelStock>> entry : stockByPumpId.entrySet()) {
			Integer petrolPumpId = entry.getKey();
			List<FuelStock> lowStocks = entry.getValue();

			// Construct notification message
			StringBuilder bodyBuilder = new StringBuilder("Low Fuel Alert:\n");
			for (FuelStock stock : lowStocks) {
				bodyBuilder.append("- ")
						.append(stock.getFuelType())
						.append(" (Current Stock: ")
						.append(stock.getCurrentStock())
						.append(" KL)\n");
			}

			NotificationDetails notification = new NotificationDetails();
			notification.setTitle("Low Fuel Stock Alert");
			notification.setSubject(bodyBuilder.toString().trim());
			notification.setNotificationType("LowFuel");
			notification.setStatus("Active");
			notification.setPetrolPumpId(petrolPumpId);

			notificationList.add(notification);
			pumpIdToBodyMap.put(petrolPumpId, bodyBuilder.toString().trim());
		}

		// Save all notifications
		List<NotificationDetails> savedNotifications = notificationDetailsRepository.saveAll(notificationList);

		// Map<PetrolPumpId, NotificationDetails>
		Map<Integer, NotificationDetails> pumpIdToNotificationMap = savedNotifications.stream()
				.collect(Collectors.toMap(NotificationDetails::getPetrolPumpId, n -> n));

		List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();

		for (Integer petrolPumpId : stockByPumpId.keySet()) {
			NotificationDetails notification = pumpIdToNotificationMap.get(petrolPumpId);

			List<User> usersForPump = adminManagerUsers.stream()
					.filter(user -> petrolPumpId.equals(employeeToPumpMap.get(user.getId())))
					.toList();

			if (usersForPump.isEmpty()) continue;

			// Prepare user notice mappings
			for (User user : usersForPump) {
				UserNoticeMapping mapping = new UserNoticeMapping();
				mapping.setReceiverId(user.getId());
				mapping.setSenderId(null);
				mapping.setIsRead(false);
				mapping.setNotificationId(notification.getId());
				userNoticMapingList.add(mapping);
			}

			// Send Push Notification (once per pump)
			List<String> deviceTokens = usersForPump.stream()
					.map(User::getDeviceId)
					.filter(Objects::nonNull)
					.distinct()
					.toList();

			if (!deviceTokens.isEmpty()) {
				NotificationRequestNew pushNotification = new NotificationRequestNew();
				pushNotification.setDeviceTokens(deviceTokens);
				pushNotification.setTitle(notification.getTitle());
				pushNotification.setBody(pumpIdToBodyMap.get(petrolPumpId));
				pushNotification.setData(Map.of(EfuelConstants.ACTION, "low_fuel_alert"));
				PushNotificationService.sendNotificationToMultipleDevices(pushNotification);
			}
		}

		// Save all user notice mappings
		userNoticeMappingRepository.saveAll(userNoticMapingList);
	}

    // Runs every day at 10 am
    @Scheduled(cron = "0 0 10 * * *")
    @Transactional
    public void oneDayIntervalNotification(){
        List<DensityRegisterNotificationSetting> notificationSettings = densityRegisterNotificationSettingRepository.findByNotificationIntervalInDays(1);
        if (CollectionUtils.isEmpty(notificationSettings)){
            System.err.println("No one day interval notification settings found");
        }

        Set<Integer> petrolPumpIds = notificationSettings.stream()
                .map(DensityRegisterNotificationSetting::getPetrolPumpId)
                .collect(Collectors.toSet());

        if (CollectionUtils.isEmpty(petrolPumpIds)) {
            System.err.println("No petrol pump ids found for one day interval notification");
        }

        // find the petrolpumpids which are not submitted density details for today
        //format into dd-MM-yyyy
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        String todayDate = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST().toLocalDate().format(formatter);
        List<Integer> petrolPumpIdsWithDensityToday = densityDetailsRepository.findAllPetrolPumpIdsByStoreDate(todayDate);
        petrolPumpIds.removeAll(petrolPumpIdsWithDensityToday);
//
        List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);

        List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
                adminManagerUsers.stream().map(User::getId).collect(Collectors.toSet())
        );
        Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
                .collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));
        for (DensityRegisterNotificationSetting setting : notificationSettings) {
            Integer petrolPumpId = setting.getPetrolPumpId();
            List<User> usersForPump = adminManagerUsers.stream()
                    .filter(user -> petrolPumpId.equals(employeeToPumpMap.get(user.getId())))
                    .toList();

            List<String> deviceTokens = usersForPump.stream()
                    .map(User::getDeviceId)
                    .filter(Objects::nonNull)
                    .distinct()
                    .toList();

            if (deviceTokens.isEmpty()) continue;

            String body = "Please remember to fill the density register for today.";

            NotificationDetails notification = new NotificationDetails();
            notification.setTitle("Density Register Reminder");
            notification.setSubject(body);
            notification.setNotificationType("DensityRegister");
            notification.setStatus("Active");
            notification.setPetrolPumpId(petrolPumpId);
            notification = notificationDetailsRepository.save(notification);

            List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();
            for (User user : usersForPump) {
                UserNoticeMapping mapping = new UserNoticeMapping();
                mapping.setReceiverId(user.getId());
                mapping.setSenderId(null);
                mapping.setIsRead(false);
                mapping.setNotificationId(notification.getId());
                userNoticMapingList.add(mapping);
            }
            userNoticeMappingRepository.saveAll(userNoticMapingList);

            NotificationRequestNew pushNotification = new NotificationRequestNew();
            pushNotification.setDeviceTokens(deviceTokens);
            pushNotification.setTitle(notification.getTitle());
            pushNotification.setBody(body);
            pushNotification.setData(Map.of(EfuelConstants.ACTION, EfuelConstants.DENSITY_REGISTER_REMINDER));
            PushNotificationService.sendNotificationToMultipleDevices(pushNotification);

            // update DensityRegisterNotificationSetting updatedAt
            setting.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
            densityRegisterNotificationSettingRepository.save(setting);
        }

    }

    // Run every 3day at 10 am
    @Scheduled(cron = "0 0 10 */3 * *")
    @Transactional
    public void threeDayIntervalNotification() {
        List<DensityRegisterNotificationSetting> notificationSettings = densityRegisterNotificationSettingRepository.findByNotificationIntervalInDays(3);
        if (CollectionUtils.isEmpty(notificationSettings)) {
            System.err.println("No 3 days interval notification settings found");
        }

        Set<Integer> petrolPumpIds = notificationSettings.stream()
                .map(DensityRegisterNotificationSetting::getPetrolPumpId)
                .collect(Collectors.toSet());

        // find the petrolpumpids which are not submitted density details for today
        //format into dd-MM-yyyy
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        String todayDate = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST().toLocalDate().format(formatter);
        List<Integer> petrolPumpIdsWithDensityToday = densityDetailsRepository.findAllPetrolPumpIdsByStoreDate(todayDate);
        petrolPumpIds.removeAll(petrolPumpIdsWithDensityToday);

        if (CollectionUtils.isEmpty(petrolPumpIds)) {
            System.err.println("No petrol pump ids found for 3 days interval notification");
        }
        List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);

        List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
                adminManagerUsers.stream().map(User::getId).collect(Collectors.toSet())
        );
        Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
                .collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));
        for (DensityRegisterNotificationSetting setting : notificationSettings) {
            Integer petrolPumpId = setting.getPetrolPumpId();
            List<User> usersForPump = adminManagerUsers.stream()
                    .filter(user -> petrolPumpId.equals(employeeToPumpMap.get(user.getId())))
                    .toList();

            List<String> deviceTokens = usersForPump.stream()
                    .map(User::getDeviceId)
                    .filter(Objects::nonNull)
                    .distinct()
                    .toList();

            if (deviceTokens.isEmpty()) continue;

            String body = "Please remember to fill the density register for today .";

            NotificationDetails notification = new NotificationDetails();
            notification.setTitle("Density Register Reminder");
            notification.setSubject(body);
            notification.setNotificationType("DensityRegister");
            notification.setStatus("Active");
            notification.setPetrolPumpId(petrolPumpId);
            notification = notificationDetailsRepository.save(notification);

            List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();
            for (User user : usersForPump) {
                UserNoticeMapping mapping = new UserNoticeMapping();
                mapping.setReceiverId(user.getId());
                mapping.setSenderId(null);
                mapping.setIsRead(false);
                mapping.setNotificationId(notification.getId());
                userNoticMapingList.add(mapping);
            }
            userNoticeMappingRepository.saveAll(userNoticMapingList);

            NotificationRequestNew pushNotification = new NotificationRequestNew();
            pushNotification.setDeviceTokens(deviceTokens);
            pushNotification.setTitle(notification.getTitle());
            pushNotification.setBody(body);
            pushNotification.setData(Map.of(EfuelConstants.ACTION, EfuelConstants.DENSITY_REGISTER_REMINDER));
            PushNotificationService.sendNotificationToMultipleDevices(pushNotification);

            // update DensityRegisterNotificationSetting updatedAt
            setting.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
            densityRegisterNotificationSettingRepository.save(setting);
        }
    }

    // Run every 7day at 10 am
    @Scheduled(cron = "0 0 10 */7 * *")
    @Transactional
    public void sevenDayIntervalNotification() {
        List<DensityRegisterNotificationSetting> notificationSettings = densityRegisterNotificationSettingRepository.findByNotificationIntervalInDays(7);
        if (CollectionUtils.isEmpty(notificationSettings)) {
            System.err.println("No 7 days interval notification settings found");
        }

        Set<Integer> petrolPumpIds = notificationSettings.stream()
                .map(DensityRegisterNotificationSetting::getPetrolPumpId)
                .collect(Collectors.toSet());

        // find the petrolpumpids which are not submitted density details for today
        //format into dd-MM-yyyy
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        String todayDate = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST().toLocalDate().format(formatter);
        List<Integer> petrolPumpIdsWithDensityToday = densityDetailsRepository.findAllPetrolPumpIdsByStoreDate(todayDate);
        petrolPumpIds.removeAll(petrolPumpIdsWithDensityToday);

        if (CollectionUtils.isEmpty(petrolPumpIds)) {
            System.err.println("No petrol pump ids found for 7 days interval notification");
        }
        List<User> adminManagerUsers = userRepository.findAllAdminManagerByPetrolPumpIds(petrolPumpIds);

        List<PetrolPumpEmployee> employeeMappings = petrolPumpEmployeeRepository.findByEmployeeIdIn(
                adminManagerUsers.stream().map(User::getId).collect(Collectors.toSet())
        );
        Map<Integer, Integer> employeeToPumpMap = employeeMappings.stream()
                .collect(Collectors.toMap(PetrolPumpEmployee::getEmployeeId, PetrolPumpEmployee::getPetrolPumpId));
        for (DensityRegisterNotificationSetting setting : notificationSettings) {
            Integer petrolPumpId = setting.getPetrolPumpId();
            List<User> usersForPump = adminManagerUsers.stream()
                    .filter(user -> petrolPumpId.equals(employeeToPumpMap.get(user.getId())))
                    .toList();

            List<String> deviceTokens = usersForPump.stream()
                    .map(User::getDeviceId)
                    .filter(Objects::nonNull)
                    .distinct()
                    .toList();

            if (deviceTokens.isEmpty()) continue;

            String body = "Please remember to fill the density register for today.";

            NotificationDetails notification = new NotificationDetails();
            notification.setTitle("Density Register Reminder");
            notification.setSubject(body);
            notification.setNotificationType("DensityRegister");
            notification.setStatus("Active");
            notification.setPetrolPumpId(petrolPumpId);
            notification = notificationDetailsRepository.save(notification);

            List<UserNoticeMapping> userNoticMapingList = new ArrayList<>();
            for (User user : usersForPump) {
                UserNoticeMapping mapping = new UserNoticeMapping();
                mapping.setReceiverId(user.getId());
                mapping.setSenderId(null);
                mapping.setIsRead(false);
                mapping.setNotificationId(notification.getId());
                userNoticMapingList.add(mapping);
            }
            userNoticeMappingRepository.saveAll(userNoticMapingList);

            NotificationRequestNew pushNotification = new NotificationRequestNew();
            pushNotification.setDeviceTokens(deviceTokens);
            pushNotification.setTitle(notification.getTitle());
            pushNotification.setBody(body);
            pushNotification.setData(Map.of(EfuelConstants.ACTION, EfuelConstants.DENSITY_REGISTER_REMINDER));
            PushNotificationService.sendNotificationToMultipleDevices(pushNotification);

            // update DensityRegisterNotificationSetting updatedAt
            setting.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
            densityRegisterNotificationSettingRepository.save(setting);
        }
    }


//    @GetMapping("/{folderName}/{fileName}")
//    public ResponseEntity<?> getImage(
//            @PathVariable String folderName,
//            @PathVariable String fileName,
//            HttpServletResponse response
//    ) {
//        try {
//            Resource image = fileHelper.fetchImage(folderName, fileName);
//
//            String contentType = Files.probeContentType(image.getFile().toPath());
//            if (contentType == null) {
//                contentType = "application/octet-stream";
//            }
//
//            return ResponseEntity.ok()
//                    .contentType(MediaType.parseMediaType(contentType))
//                    .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + fileName + "\"")
//                    .body(image);
//
//        } catch (IllegalArgumentException e) {
//            return ResponseEntity.badRequest().body(Map.of());
//        } catch (IOException e) {
//            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of()
//            );
//        } catch (RuntimeException e) {
//            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of()
//            );
//        } catch (Exception e) {
//            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of()
//            );
//        }
//    }


    @GetMapping("/{folderName}/{fileName}")
    public ResponseEntity<?> getFile(
            @PathVariable String folderName,
            @PathVariable String fileName
    ) {
        try {
            // ✅ Fetch file as Resource
            Resource resource = fileHelper.fetchImage(folderName, fileName);

            // ✅ Detect content type
            String contentType = URLConnection.guessContentTypeFromName(fileName);
            if (contentType == null) {
                // fallback: check file extension manually
                if (fileName.toLowerCase().endsWith(".pdf")) {
                    contentType = "application/pdf";
                } else if (fileName.toLowerCase().endsWith(".jpg") || fileName.toLowerCase().endsWith(".jpeg")) {
                    contentType = "image/jpeg";
                } else if (fileName.toLowerCase().endsWith(".png")) {
                    contentType = "image/png";
                } else if (fileName.toLowerCase().endsWith(".gif")) {
                    contentType = "image/gif";
                } else {
                    contentType = "application/octet-stream"; // default
                }
            }

            // ✅ Stream file (image/pdf/any type)
            InputStreamResource inputStreamResource = new InputStreamResource(resource.getInputStream());

            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType(contentType))
                    .cacheControl(CacheControl.maxAge(30, TimeUnit.DAYS).cachePublic()) // caching
                    .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + fileName + "\"")
                    .body(inputStreamResource);

        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", "Invalid input"));
        } catch (FileNotFoundException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("error", "File not found"));
        } catch (IOException e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "I/O error"));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("error", "Unexpected error"));
        }
    }



}
