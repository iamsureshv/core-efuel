//package com.efuel.controller;
//
//import java.util.List;
//import java.util.Map;
//import java.util.stream.Collectors;
//
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.http.ResponseEntity;
//import org.springframework.security.authentication.AuthenticationManager;
//import org.springframework.security.authentication.BadCredentialsException;
//import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
//import org.springframework.security.core.Authentication;
//import org.springframework.security.core.context.SecurityContextHolder;
//import org.springframework.security.crypto.password.PasswordEncoder;
//import org.springframework.validation.annotation.Validated;
//import org.springframework.web.bind.annotation.CrossOrigin;
//import org.springframework.web.bind.annotation.PostMapping;
//import org.springframework.web.bind.annotation.RequestBody;
//import org.springframework.web.bind.annotation.RequestMapping;
//import org.springframework.web.bind.annotation.RequestParam;
//import org.springframework.web.bind.annotation.RestController;
//import com.efuel.constants.EfuelConstants;
//import com.efuel.model.CustomUserBean;
//import com.efuel.model.User;
//import com.efuel.model.UserToken;
//import com.efuel.repository.RoleMasterRepository;
//import com.efuel.repository.RoleRepository;
//import com.efuel.repository.UserRepository;
//import com.efuel.repository.UserTokenRepository;
//import com.efuel.response.AuthResponse;
//import com.efuel.security.JwtTokenUtil;
//
//import jakarta.servlet.http.HttpServletRequest;
//import jakarta.servlet.http.HttpServletResponse;
//import lombok.extern.slf4j.Slf4j;
//
//@RestController
//@CrossOrigin()
//@Slf4j
//@RequestMapping("/mps/auth")
//public class AuthController {
//	@Autowired
//	private UserRepository userRepository;
//	@Autowired
//	private RoleRepository roleRepository;
//	@Autowired
//	private RoleMasterRepository roleMasterRepository;
//	@Autowired
//	private AuthenticationManager authenticationManager;
//	@Autowired
//	private JwtTokenUtil jwtTokenUtil;
//	@Autowired
//	private UserTokenRepository userTokenRepository;
//	@Autowired
//	private PasswordEncoder encoder;
//	@Autowired
//	private com.efuel.security.JwtService jwtService;
//
//	@PostMapping("/login")
//	public ResponseEntity<?> userLogin(@Validated @RequestBody User user, @RequestParam("userRole") String userRole,
//			@RequestParam("deviceId") String deviceId, HttpServletRequest request) {
//
//		try {
//			log.debug("AuthController -- userLogin for new register request");
//			Authentication authentication = null;
//			String password = "Welcome@123";
//			User usr = userRepository.findByEmail(user.getEmailId()).orElse(null);
//
//			if (usr != null && encoder.matches(password, usr.getPassword())) {
//				System.err.println(usr.getCreatedDate());
//				return ResponseEntity.ok(Map.of(EfuelConstants.MESSAGE, "Approval is pending from admin",
//						EfuelConstants.STATUS, "not_approved", " for user id", usr.getId()));
//			}
//
//			if (usr != null && usr.getStatus().equals(EfuelConstants.STATUS_INACTIVE)) {
//				return ResponseEntity.ok(Map.of(EfuelConstants.MESSAGE,
//						"Your account is not activated yet. Please contact admin for further details.",
//						EfuelConstants.STATUS, EfuelConstants.STATUS_INACTIVE));
//			}
//			try {
//				authentication = authenticationManager
//						.authenticate(new UsernamePasswordAuthenticationToken(user.getEmailId(), user.getPassword()));
//				SecurityContextHolder.getContext().setAuthentication(authentication);
//			} catch (BadCredentialsException bad) {
//				return ResponseEntity
//						.ok(Map.of(EfuelConstants.MESSAGE, "Bad credentials: Please provide valid credentials! ",
//								EfuelConstants.STATUS, EfuelConstants.ERROR));
//			}
//			String token = jwtTokenUtil.generateJwtToken(authentication);
//			CustomUserBean userBean = (CustomUserBean) authentication.getPrincipal();
//			List<String> roles = userBean.getAuthorities().stream().map(auth -> auth.getAuthority())
//					.collect(Collectors.toList());
//			AuthResponse authResponse = new AuthResponse();
//			String jwtToken = jwtService.generateToken(userBean, usr, roles);
//			authResponse.setRoles(roles);
//			authResponse.setEmail(usr.getEmailId());
//			authResponse.setEmpId(usr.getId().toString());
//			authResponse.setId(String.valueOf(usr.getId()));
//			authResponse.setName(usr.getFullName());
//			authResponse.setToken(jwtToken);
//			authResponse.setMessage("Success");
//
//		} catch (Exception e) {
//			e.printStackTrace();
//			return ResponseEntity
//					.ok(Map.of(EfuelConstants.MESSAGE, "Please check your emailId or password and try again !",
//							EfuelConstants.STATUS, EfuelConstants.ERROR));
//		}
//		return ResponseEntity.ok(Map.of(EfuelConstants.MESSAGE, "Unauthorized access !",
//				EfuelConstants.STATUS, EfuelConstants.ERROR));
//	}
//
////	@PostMapping(value = "/signup", consumes = { MediaType.APPLICATION_JSON_VALUE,
////			MediaType.MULTIPART_FORM_DATA_VALUE })
////	public ResponseEntity<String> userSignup(@RequestPart("userData") String userData,
////			@RequestPart("picture") MultipartFile picture) {
////		try {
////			SignupRequest signupRequest = getUserJson(userData);
////			if (signupRequest.getEmailId() == null && signupRequest.getMobile() != null
////					|| signupRequest.getEmailId().isEmpty()) {
////				return ResponseEntity.ok("Email or mobile can not be empty");
////			}
////
////			if (signupRequest.getEmailId() != null
////					&& userRepository.existsByEmailIdAndPhone(signupRequest.getEmailId(),
////							signupRequest.getMobile()) != null
////					|| userRepository.existsByEmailId(signupRequest.getEmailId())) {
////				return ResponseEntity.ok("User is already exists");
////			}
////
////			User user = new User();
////			Set<Role> roles = new HashSet<>();
////			user.setFullName(signupRequest.getFullName());
////			user.setEmailId(signupRequest.getEmailId());
////			user.setPassword(encoder.encode(signupRequest.getPassword()));
////			log.debug("Encoded password--- " + user.getPassword());
////			String[] roleArr = signupRequest.getRoles();
////			user.setMobile(signupRequest.getMobile());
////			user.setAddress(signupRequest.getAddress());
////			user.setPinCode(signupRequest.getPinCode());
////			user.setAge(signupRequest.getAge());
////			user.setState(signupRequest.getState());
////			user.setUserName(signupRequest.getUserName());
////			user.setGender(signupRequest.getGender());
////			if (signupRequest.getApartmentId() != null) {
////
////				Apartment apartment = apartmentRepository
////						.getAprtmentById(Integer.valueOf(signupRequest.getApartmentId()));
////				if (apartment != null) {
////					user.setApartmentId(apartment.getId());
////				}
////			}
////			user.setStatus(EfuelConstants.STATUS_ACTIVE);
////
////			if (roleArr == null || Arrays.asList(roleArr).isEmpty()) {
////				return ResponseEntity.ok("No role provided for the user!");
////			}
////			for (String role : roleArr) {
////				switch (role.toLowerCase()) {
////				case "admin":
////					roles.add(roleRepository.findByRoleName(Roles.ROLE_ADMIN.toString()));
////					break;
////				case "flatowner":
////					roles.add(roleRepository.findByRoleName(Roles.ROLE_FLAT_OWNER.toString()));
////					break;
////				case "flattenant":
////					roles.add(roleRepository.findByRoleName(Roles.ROLE_FLAT_TENANT.toString()));
////					break;
////				case "security":
////					roles.add(roleRepository.findByRoleName(Roles.ROLE_SECURITY.toString()));
////					break;
////				case "backend":
////					roles.add(roleRepository.findByRoleName(Roles.ROLE_APP_OWNER.toString()));
////					break;
////				default:
////					return ResponseEntity.ok("Specified role not found " + role);
////				}
////			}
////			if (picture != null && !picture.isEmpty()) {
////				user.setProfilePicture(
////						userService.addUserImage(picture, user.getApartmentId(), EfuelConstants.IMAGE_TYPE_PROFILE));
////			}
////
////			User savedUser = userRepository.save(user);
////			RoleMaster roleMaster = new RoleMaster();
////			for (Role role : roles) {
////				roleMaster.setRoleId(role.getId());
////				roleMaster.setUserId(savedUser.getId());
////				roleMasterRepository.save(roleMaster);
////			}
////			if (savedUser != null && !roles.isEmpty()) {
////				return ResponseEntity.ok("User signed up successfully");
////			} else {
////				return ResponseEntity.badRequest().body("something went wrong");
////			}
////
////		} catch (Exception e) {
////			e.printStackTrace();
////		}
////		return null;
////	}
//
////	@PostMapping("/resetPassword")
////	public ResponseEntity<?> resetPassword(@RequestParam String newPassword, @RequestParam String oldPassword,
////			@RequestParam String emailId, @RequestParam Integer apartmentId) {
////		User user = userRepo.findByEmailIdAndApartmentId(emailId, apartmentId);
////
////		if (user != null && user.getPassword() != null && !encoder.matches(oldPassword, user.getPassword())) {
////			return ResponseEntity.ok(Map.of(EfuelConstants.MESSAGE, "Enter correct current password!!",
////					EfuelConstants.STATUS, EfuelConstants.ERROR));
////		}
////
////		else if (user != null && user.getPassword() != null && encoder.matches(oldPassword, user.getPassword())) {
////			user.setPassword(encoder.encode(newPassword));
////			userRepo.save(user);
////			return ResponseEntity.ok(Map.of(EfuelConstants.MESSAGE, "Password reset successfully.",
////					EfuelConstants.STATUS, EfuelConstants.SUCCESS));
////		} else
////			return ResponseEntity.ok(Map.of(EfuelConstants.MESSAGE, "password reset failed try after sometime.",
////					EfuelConstants.STATUS, EfuelConstants.ERROR));
////	}
//
//	@PostMapping({ "/logout" })
//	public String fetchSignoutSite(HttpServletRequest request, HttpServletResponse response,
//			@RequestParam Integer userId) {
//
//		jakarta.servlet.http.HttpSession session = request.getSession();
//		SecurityContextHolder.clearContext();
//
//		UserToken userToken = userTokenRepository.findByUserId(userId);
//		if (userToken != null) {
//			userTokenRepository.delete(userToken);
//		}
//		if (session != null) {
//			session.removeAttribute("logonSessData");
//			session.removeAttribute("JSESSIONID");
//			session.invalidate();
//		}
//		String token = jwtTokenUtil.extractTokenFromRequest(request);
//
//		return "Log out successfull";
//	}
//}
