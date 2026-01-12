package com.efuel.service;

import com.efuel.input.*;
import com.efuel.model.Certificate;
import com.efuel.model.SubscriptionDetails;
import com.efuel.model.User;
import com.efuel.response.CreditRequestResponse;
import com.efuel.response.NotificationResponse;
import com.efuel.response.UserResponseDTO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.lang.management.MemoryUsage;
import java.util.List;
import java.util.Map;

@Service
public interface UserService {

    User createUser(AddUserInput request);

    Map<String, Object> getAllEmployee(Integer petrolPumpId) throws Exception;

    Map<String, Object> addDispensingUnit(String dispensingUnitData, MultipartFile file) throws Exception;

    Map<String, Object> getAllDispensingUnit(Integer petrolPumpId);

    Map<String, Object> deleteDispensingUnit(Integer dispensingUnitId);

    Map<String, Object> updateDispensingUnit(String dispensingUnitInputData, MultipartFile file) throws Exception;

    Map<String,Object> uploadCertificate(String certificateData, List<MultipartFile> files) throws Exception;

    Map<String,Object> updatedCertificate(String certificateData, List<MultipartFile> files) throws Exception;

    Map<String,Object> deleteCertificate(Integer certificateId) throws Exception;

    Map<String,Object> getAllCertificate(Integer petrolPumpId) throws Exception;

    Map<String, Object> addDailyCompliance(String dailyComplianceData, MultipartFile file) throws Exception;

    Map<String, Object> getAllComplianceDats(Integer petrolPumpId);

    Map<String, Object> editDailyCompliance(String dailyComplianceInputData, MultipartFile file) throws Exception;

    Map<String, Object> getComplianceDetailsByDate(String date, Integer petrolPumpId);

    Map<String, Object> createAnnouncement(AnnouncementInput announcementInput);

    Map<String, Object> getAdminProfileDetails(Integer UserId, Integer petrolPumpId) throws Exception;

    Map<String, Object> editAdminProfile(String userData, MultipartFile file) throws Exception;

    Map<String, Object> addEmployee(String employeeData, MultipartFile profileImage, MultipartFile panImage, MultipartFile aadharImage, MultipartFile bankPassbookImage, MultipartFile policeVerificationImage) throws Exception;

    Map<String, Object> removeEmployee(Integer employeeId);

    Map<String, Object> editEmployee(String employeeData, MultipartFile profileImage, MultipartFile panImage, MultipartFile aadharImage, MultipartFile bankPassbookImage, MultipartFile policeVerificationImage) throws Exception;

    Map<String, Object> getAllEmployeePanAddharPolicVerification(Integer userId) throws Exception;

    Map<String, Object> getAttendanceDetails(Integer userId);

    byte[] getAttendanceExcel(Integer userId, String fromDate, String toDate) throws IOException;

    byte[] getEmployeeExcel(Integer petrolPumpId, String fromDate, String toDate) throws IOException;

    Map<String, Object> getAllAcceptedTransactionType(Integer petrolPumpId);

    Map<String, Object> activeOrInactiveTransactionType(Integer id, Boolean isActive);

    Map<String, Object> getDgFuelAndExpenseStatus(Integer petrolPumpId);

    Map<String, Object> activeOrInactiveDgFuelAndExpenseStatus(Integer id, Boolean isActive);

    Map<String, Object> notificationSettingsForDensityRegister(Integer petrolPumpId, String notificationType);

    Map<String, Object> getCustomerProfileDetails(Integer petrolPumpId, Integer customerId) throws Exception;

    Map<String, Object> deleteCreditCustomer(Integer customerId);

    Map<String, Object> sendOtp(String emailId);

    List<NotificationResponse> sendAllNotifications(Integer userId, Integer petrolPumpId);

    Map<String, Object> validateOtp(String emailId, String otp);

    Map<String, Object> resetPassword(ResetPasswordInput resetPasswordInput);

    Map<String, Object> editCustomerAttendanceProfilePic(String profileData, MultipartFile file) throws Exception;

    String markSelectedNotificationsAsRead(Integer userId, Integer petrolPumpId, List<Integer> notificationIds);

    Map<String, Object> updatePassword(PasswordInput passwordInput);

    Map<String, Object> reNewSubscription(SubscriptionDetailsInput subscriptionDetailsInput) throws Exception;

    Map<String, Object> getAllPendingSubscriptionApproval();

    Map<String, Object> approveSubscription(SubscriptionDetailsInput subscriptionDetailsInput) throws Exception;

    CreditRequestResponse getCreditRequest(Integer petrolPumpId, Integer userId);

    public List<UserResponseDTO> getUsersByPumpAndRole(Integer petrolPumpId, Integer roleId);

    void  sendExpiringCertificateNotifications();

}
