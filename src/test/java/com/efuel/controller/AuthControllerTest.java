//package com.efuel.controller;
//
//import com.efuel.constants.EfuelConstants;
//import com.efuel.input.AuthRequest;
//import com.efuel.input.ResetPasswordInput;
//import com.efuel.model.*;
//import com.efuel.repository.*;
//import com.efuel.security.CustomUserDetailsService;
//import com.efuel.security.JwtUtil;
//import com.efuel.service.StockService;
//import com.efuel.service.UserService;
//import com.efuel.helper.PushNotificationService;
//import org.junit.jupiter.api.BeforeEach;
//import org.junit.jupiter.api.Test;
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
//import org.springframework.boot.test.mock.mockito.MockBean;
//import org.springframework.http.MediaType;
//import org.springframework.security.authentication.*;
//import org.springframework.security.core.Authentication;
//import org.springframework.security.core.userdetails.UserDetails;
//import org.springframework.test.web.servlet.MockMvc;
//import java.util.Collections;
//import java.util.Map;
//import java.util.Optional;
//
//import static org.mockito.Mockito.*;
//import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
//import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
//import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
//
//import com.fasterxml.jackson.databind.ObjectMapper;
//
//@WebMvcTest(AuthController.class)
//public class AuthControllerTest {
//
//    @Autowired
//    private MockMvc mockMvc;
//
//    @MockBean
//    private UserRepository userRepository;
//    @MockBean
//    private AuthenticationManager authenticationManager;
//    @MockBean
//    private CustomUserDetailsService userDetailsService;
//    @MockBean
//    private JwtUtil jwtUtil;
//    @MockBean
//    private PetrolPumpEmployeeRepository petrolPumpEmployeeRepository;
//    @MockBean
//    private SubscriptionDetailsRepository subscriptionDetailsRepository;
//    @MockBean
//    private UserService userService;
//    @MockBean
//    private NonFuelStockRepository nonFuelStockRepository;
//    @MockBean
//    private StockService stockService;
//    @MockBean
//    private PushNotificationService pushNotificationService;
//    @MockBean
//    private NotificationDetailsRepository notificationDetailsRepository;
//    @MockBean
//    private UserNoticeMappingRepository userNoticeMappingRepository;
//
//    private ObjectMapper objectMapper;
//
//    @BeforeEach
//    void setup() {
//        objectMapper = new ObjectMapper();
//    }
//
//    @Test
//    void testLoginSuccess() throws Exception {
//        AuthRequest request = new AuthRequest("user@example.com", "password", "device123");
//
//        User mockUser = new User();
//        mockUser.setId(32);
//        mockUser.setEmailId("user@example.com");
//        mockUser.setFullName("John Doe");
//        mockUser.setDeviceId("oldDevice");
//        mockUser.setFirstTimeLogin(false);
//        mockUser.setIsSubscribed(true);
//        Role role = new Role();
//        role.setRoleName(Roles.CUSTOMER_ATTENDANT);
//        role.setIsActive(true);
//        mockUser.setRole(role);
//        mockUser.setProfilePicture("profile.jpg");
//
//        when(userRepository.findByEmailIdOrMobile(request.getEmailOrMobile()))
//                .thenReturn(Optional.of(mockUser));
//
//        PetrolPumpEmployee employee = PetrolPumpEmployee.builder()
//                .id(1)
//                .petrolPumpId(2)
//                .employeeId(32) // match user ID
//                .build();
//
//        when(petrolPumpEmployeeRepository.findByEmployeeId(32))
//                .thenReturn(Optional.of(employee));
//
//        when(authenticationManager.authenticate(any()))
//                .thenReturn(mock(Authentication.class));
//
//        UserDetails mockDetails = mock(UserDetails.class);
//        when(userDetailsService.loadUserByUsername("user@example.com")).thenReturn(mockDetails);
//
//        when(jwtUtil.generateToken(mockDetails)).thenReturn("mocked-token");
//
//        when(subscriptionDetailsRepository.findSubscriptionEndDateByPetrolPumpId(2))
//                .thenReturn("2025-12-31");
//
//        mockMvc.perform(post("/efuel/auth/login")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(request)))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$.token").value("mocked-token"))
//                .andExpect(jsonPath("$.email").value("user@example.com"))
//                .andExpect(jsonPath("$.name").value("John Doe"))
//                .andExpect(jsonPath("$.message").value(EfuelConstants.LOGIN_SUCCESSFUL));
//    }
//
//    @Test
//    void testLoginUserNotFound() throws Exception {
//        AuthRequest request = new AuthRequest("invalid@example.com", "password", "device123");
//
//        when(userRepository.findByEmailIdOrMobile(request.getEmailOrMobile()))
//                .thenReturn(Optional.empty());
//
//        mockMvc.perform(post("/efuel/auth/login")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(request)))
//                .andExpect(status().isNotFound())
//                .andExpect(jsonPath("$.message").value(EfuelConstants.USER_NOT_FOUND));
//    }
//
//    @Test
//    void testLoginBadCredentials() throws Exception {
//        AuthRequest request = new AuthRequest("user@example.com", "wrong-password", "device123");
//
//        User mockUser = new User();
//        mockUser.setId(1);
//        mockUser.setEmailId("user@example.com");
//        mockUser.setDeviceId("device123");
//        Role role = new Role();
//        role.setRoleName(Roles.CUSTOMER_ATTENDANT); // Correct enum usage
//        role.setIsActive(true);           // Optional
//        mockUser.setRole(role);
//
//        when(userRepository.findByEmailIdOrMobile(request.getEmailOrMobile()))
//                .thenReturn(Optional.of(mockUser));
//
//        when(petrolPumpEmployeeRepository.findByEmployeeId(1))
//                .thenReturn(Optional.empty());
//
//        when(authenticationManager.authenticate(any()))
//                .thenThrow(new BadCredentialsException("Bad credentials"));
//
//        mockMvc.perform(post("/efuel/auth/login")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(request)))
//                .andExpect(status().isUnauthorized())
//                .andExpect(jsonPath("$.message").value("Incorrect password."));
//    }
//
//    @Test
//    void testLoginMissingFields() throws Exception {
//        AuthRequest request = new AuthRequest("", "", "device123");
//
//        mockMvc.perform(post("/efuel/auth/login")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(request)))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value("Email/Mobile and Password must not be empty."));
//    }
//
//
//    @Test
//    void testSendOtpSuccess() throws Exception{
//        String email = "user@mailinator.com";
//        Map<String, Object> mockMap = Collections.singletonMap("otp", "123456");
//        when(userService.sendOtp(email)).thenReturn(mockMap);
//        mockMvc.perform(post("/efuel/auth/sendOtp")
//                .param("emailId",email)
//                .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$.otp").value("123456"));
//    }
//
//    @Test
//    void testSendOtpMissingEmail() throws Exception{
//        String errorMsg = EfuelConstants.NEED_ALL_DETAILS;
//        when(userService.sendOtp("")).thenThrow(new RuntimeException(errorMsg));
//        mockMvc.perform(post("/efuel/auth/sendOtp")
//                        .param("emailId","")
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(errorMsg));
//    }
//
//    @Test
//    void testSendOtpForUserNotExist() throws Exception{
//        String email = "user@mailinator.com";
//        String errorMsg = EfuelConstants.USER_NOT_FOUND;
//        when(userService.sendOtp(email)).thenThrow(new RuntimeException(errorMsg));
//        mockMvc.perform(post("/efuel/auth/sendOtp")
//                        .param("emailId",email)
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(errorMsg));
//    }
//
//    @Test
//    void testSendOtpInternalServerError() throws Exception {
//        String email = "user@mailinator.com";
//        String errorMessage = "Unexpected Error";
//
//        when(userService.sendOtp(email)).thenThrow(new RuntimeException(errorMessage));
//
//        mockMvc.perform(post("/efuel/auth/sendOtp")
//                        .param("emailId", email)
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isInternalServerError())
//                .andExpect(jsonPath("$.message").value(errorMessage));
//    }
//
//
//
//    @Test
//    void testValidateOtpSuccess() throws Exception {
//        String email = "user@mailinator.com";
//        String otp = "123456";
//        Map<String, Object> response = Map.of(EfuelConstants.MESSAGE, "Otp validate successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//        when(userService.validateOtp(email, otp)).thenReturn(response);
//        mockMvc.perform(post("/efuel/auth/validateOtp")
//                .param("emailId", email)
//                .param("otp", otp)
//                .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$.message").value("Otp validate successfully"))
//                .andExpect(jsonPath("$.status").value(EfuelConstants.STATUS_SUCCESS));
//    }
//
//    @Test
//    void validateOtpForMissingEmailAndOtp() throws Exception {
//        String errorMsg = EfuelConstants.NEED_ALL_DETAILS;
//        when(userService.validateOtp("","")).thenThrow(new RuntimeException(errorMsg));
//        mockMvc.perform(post("/efuel/auth/validateOtp")
//                        .param("emailId", "")
//                        .param("otp", "")
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(errorMsg));
//    }
//
//    @Test
//    void testValidateOtpOtpNotFoundOrUsed() throws Exception {
//        String email = "user@mailinator.com";
//        String otp = "123456";
//        when(userService.validateOtp(email,otp)).thenThrow(new RuntimeException(EfuelConstants.NO_OTP_FOUND_FOR_THIS_EMAIL_OR_OTP_ALREADY_USED_EXPIRED));
//        mockMvc.perform(post("/efuel/auth/validateOtp")
//                        .param("emailId", email)
//                        .param("otp", otp)
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(EfuelConstants.NO_OTP_FOUND_FOR_THIS_EMAIL_OR_OTP_ALREADY_USED_EXPIRED));
//
//    }
//
//    @Test
//    void testValidateOtpExpiredOtp() throws Exception{
//        String email = "user@mailinator.com";
//        String otp = "123456";
//        when(userService.validateOtp(email,otp)).thenThrow(new RuntimeException(EfuelConstants.OTP_HAS_EXPIRED));
//        mockMvc.perform(post("/efuel/auth/validateOtp")
//                        .param("emailId", email)
//                        .param("otp", otp)
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(EfuelConstants.OTP_HAS_EXPIRED));
//
//    }
//
//    @Test
//    void testValidateOtpForInvalidOtp() throws Exception {
//        String email = "user@mailinator.com";
//        String otp = "123456";
//        when(userService.validateOtp(email,otp)).thenThrow(new RuntimeException(EfuelConstants.INVALID_OTP));
//        mockMvc.perform(post("/efuel/auth/validateOtp")
//                        .param("emailId", email)
//                        .param("otp", otp)
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(EfuelConstants.INVALID_OTP));
//    }
//
//    @Test
//    void testValidateOtpInternalServerError() throws Exception {
//        String email = "user@mailinator.com";
//        String otp = "123456";
//        String errorMessage = "Unexpected Error";
//
//        when(userService.validateOtp(email, otp)).thenThrow(new RuntimeException(errorMessage));
//
//        mockMvc.perform(post("/efuel/auth/validateOtp")
//                        .param("emailId", email)
//                        .param("otp", otp)
//                        .contentType(MediaType.APPLICATION_JSON))
//                .andExpect(status().isInternalServerError())
//                .andExpect(jsonPath("$.message").value(errorMessage));
//    }
//
//    @Test
//    void resetPasswordSuccess() throws Exception {
//        ResetPasswordInput input = new ResetPasswordInput("user@mailinator.com", "pass", "pass");
//
//        when(userService.resetPassword(any())).thenReturn(
//                Map.of(EfuelConstants.MESSAGE, "Password has been changed successfully.", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS)
//        );
//        mockMvc.perform(put("/efuel/auth/resetPassword")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(input)))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$.message").value("Password has been changed successfully."))
//                .andExpect(jsonPath("$.status").value(EfuelConstants.STATUS_SUCCESS));
//    }
//
//    @Test
//    void resetPasswordMissingInputs() throws Exception {
//        ResetPasswordInput input = new ResetPasswordInput(null, "pass", "pass");
//        String errorMsg = EfuelConstants.NEED_ALL_DETAILS;
//        when(userService.resetPassword(any())).thenThrow(new RuntimeException(errorMsg));
//        mockMvc.perform(put("/efuel/auth/resetPassword")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(input)))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(errorMsg));
//    }
//
//    @Test
//    void resetPasswordUserNotFound() throws Exception {
//        ResetPasswordInput input = new ResetPasswordInput("user@mailinator.com", "pass", "pass");
//        String errorMsg = EfuelConstants.USER_NOT_FOUND;
//        when(userService.resetPassword(any())).thenThrow(new RuntimeException(errorMsg));
//        mockMvc.perform(put("/efuel/auth/resetPassword")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(input)))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value(errorMsg));
//    }
//
//    @Test
//    void testResetPasswordInternalServerError() throws Exception {
//        ResetPasswordInput input = new ResetPasswordInput("user@mailinator.com", "pass", "pass");
//        String errorMessage = "Unexpected Error";
//
//        when(userService.resetPassword(any())).thenThrow(new RuntimeException(errorMessage));
//
//        mockMvc.perform(put("/efuel/auth/resetPassword")
//                        .contentType(MediaType.APPLICATION_JSON)
//                .contentType(MediaType.APPLICATION_JSON)
//                .content(objectMapper.writeValueAsString(input)))
//                .andExpect(status().isInternalServerError())
//                .andExpect(jsonPath("$.message").value(errorMessage));
//    }
//
//
//}
