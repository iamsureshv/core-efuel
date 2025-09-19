package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.*;
import com.efuel.model.User;
import com.efuel.repository.UserRepository;
import com.efuel.response.AttendantListResponse;
import com.efuel.response.CreditRequestResponse;
import com.efuel.response.FuelPriceResponse;
import com.efuel.response.NotificationResponse;
import com.efuel.service.PetrolPumpService;
import com.efuel.service.TankService;
import com.efuel.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.*;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.*;

@Slf4j
@RestController
@RequestMapping("efuel/user")
@RequiredArgsConstructor
public class UserController {

    public static final String YOUR_GIVEN_NOTIFICATION_TYPE_AND_EXISTING_NOTIFICATION_TYPE_IS_SAME_PLEASE_PROVIDE_DIFFERENT_NOTIFICATION_TYPE = "Your given notification type and existing notification type is same please provide different notification type";
    public static final String YOUR_GIVEN_STATUS_AND_EXISTING_STATUS_IS_SAME_PLEASE_PROVIDE_DIFFERENT_STATUS = "Your given status and existing status is same please provide different status";
    private final UserService userService;
    private final PetrolPumpService petrolPumpService;
    private final UserRepository userRepository;
    private final TankService tankService;


    Map<String, Object> response = new HashMap<>();
    /*
   This API works in the case of adding the details of user
    */
    @PostMapping("/create")
    public ResponseEntity<?> createUser(@RequestBody AddUserInput request) {
        try {
            User user = userService.createUser(request);
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            response.put(EfuelConstants.MESSAGE, "User created successfully with ID: " + user.getId());
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
            response.put(EfuelConstants.MESSAGE, e.getMessage());
            return ResponseEntity.status(400).body(response);
        } catch (Exception e) {
            log.error("Error creating user", e);
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
            response.put(EfuelConstants.MESSAGE, "Error creating user: " + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    /*
   This API works in the case of getting all the details of an employee
    */
    @GetMapping("/viewallemployee")
    public ResponseEntity<?> getAllEmployeeDetails(@RequestParam Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = userService.getAllEmployee(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
  This API works in the case of getting all the document details of an employee
   */
    @GetMapping("/employeedocument")
    public ResponseEntity<?> getAllEmployeeDocument(@RequestParam Integer userId) throws Exception {
        try {
            Map<String, Object> response = userService.getAllEmployeePanAddharPolicVerification(userId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
    This API works in the case of getting all the attendance details of an employee
    */
    @GetMapping("/getemployeeattendance")
    public ResponseEntity<?> getEmployeeAttendanceDetails(@RequestParam Integer userId) throws Exception {
        try {
            Map<String, Object> response = userService.getAttendanceDetails(userId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
    This API works in the case of getting all the attendance details of an employee in excel format
    */
    @GetMapping("/getallemployeeexcel")
    public ResponseEntity<?> getAllEmployeeDetailsExcel(
            @RequestParam Integer petrolPumpId,
            @RequestParam String fromDate,
            @RequestParam String toDate) throws Exception {
        try {
            byte[] excelBytes = userService.getEmployeeExcel(petrolPumpId, fromDate, toDate);
            ByteArrayResource resource = new ByteArrayResource(excelBytes);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
            headers.setContentDisposition(ContentDisposition.builder("attachment")
                    .filename("Employee_Report.xlsx")
                    .build());

            return ResponseEntity.ok()
                    .headers(headers)
                    .contentLength(resource.contentLength())
                    .body(resource);

        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NO_ATTENDANCE_DATA_FOUND_FOR_THE_GIVEN_DATE_REANGE)){
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
    This API works in the case of getting all the attendance details of an employee in excel format
    */
    @GetMapping("/getemployeeattendanceexcel")
    public ResponseEntity<?> getEmployeeAttendanceDetailsExcel(
            @RequestParam Integer userId,
            @RequestParam String fromDate,
            @RequestParam String toDate) throws Exception {
        try {
            byte[] excelBytes = userService.getAttendanceExcel(userId, fromDate, toDate);
            ByteArrayResource resource = new ByteArrayResource(excelBytes);

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_OCTET_STREAM);
            headers.setContentDisposition(ContentDisposition.builder("attachment")
                    .filename("Attendance_Report.xlsx")
                    .build());

            return ResponseEntity.ok()
                    .headers(headers)
                    .contentLength(resource.contentLength())
                    .body(resource);

        } catch (RuntimeException e) {
            return ResponseEntity.status(404).body(Map.of(EfuelConstants.MESSAGE, e.getMessage()));
        } catch (Exception e) {
            return ResponseEntity.status(500).body(Map.of(EfuelConstants.MESSAGE, e.getMessage()));
        }

    }
    /*
     * This api for register petrol pump
     */
    @PostMapping("/registerpetrolpump")
    public ResponseEntity<?> registerPetrolPump(@RequestBody PetrolPumpRequest request){
        try {
            Map<String, Object> response = petrolPumpService.registerPetrolPump(request);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     * This api for creating dispensing unit
     */
    @PostMapping("/adddispensingunit")
    public ResponseEntity<?> addDispensingUnit(@RequestPart(required = false) String dispensingUnitInputData, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String, Object> response = userService.addDispensingUnit(dispensingUnitInputData,file);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){

                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
     * This api for get all dispensing unit
     */
    @GetMapping("/getalldispensingunit")
    public ResponseEntity<?> getAllDispensingUnit(@RequestParam Integer petrolPumpId){
        try {
            Map<String, Object> response = userService.getAllDispensingUnit(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
     * This api for deleting dispensing unit
     */
    @DeleteMapping("/deletedispensingunit")
    public ResponseEntity<?> deleteDispensingUnit(@RequestParam Integer dispensingUnitId){
        try {
            Map<String, Object> response = userService.deleteDispensingUnit(dispensingUnitId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
    * This api for updating dispensing unit
    * */
    @PutMapping("/updatedispensingunit")
    public ResponseEntity<?> updateDispensingUnit(@RequestPart(required = false) String dispensingUnitInputData, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String, Object> response = userService.updateDispensingUnit(dispensingUnitInputData,file);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
    This api for upload certificate of petrol pump
     */
    @PostMapping("/certificateupload")
    public ResponseEntity<?> uploadCertificate(@RequestPart String certificateData, @RequestPart(required = false) List<MultipartFile> files) throws Exception {
        try {
            Map<String, Object> response = userService.uploadCertificate(certificateData,files);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
    This api for update certificate of petrol pump
     */
    @PutMapping("/updatecertificate")
    public ResponseEntity<?> updateCertificate(@RequestPart String certificateData, @RequestPart(required = false) List<MultipartFile> files) throws Exception {
        try {
            Map<String, Object> response = userService.updatedCertificate(certificateData,files);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CERTIFICATE_NOT_FOUNND)){
                return ResponseEntity.status(HttpStatus.OK).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
    This api for update certificate of petrol pump
     */
    @DeleteMapping("/deletecertificate")
    public ResponseEntity<?> deleteCertificate(@RequestParam(required = false) Integer certificateId) throws Exception {
        try {
            Map<String, Object> response = userService.deleteCertificate(certificateId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CERTIFICATE_NOT_FOUNND)){
                return ResponseEntity.status(HttpStatus.OK).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
    This api for get all certificate of petrol pump
     */
    @GetMapping("/getallcertificate")
    public ResponseEntity<?> getAllCertificate(@RequestParam(required = false) Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = userService.getAllCertificate(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CERTIFICATE_NOT_FOUNND)){
                return ResponseEntity.status(HttpStatus.OK).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
    This api for create compliance of petrol pump
     */
    @PostMapping("/createcompliance")
    public ResponseEntity<?> createCompliance(@RequestPart String dailyComplianceData, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String, Object> response = userService.addDailyCompliance(dailyComplianceData, file);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }

    }


    /*
    This api for get all compliance dates of petrol pump
     */
    @GetMapping("/getallcompiancedate")
    public ResponseEntity<?> getAllComplianceDate(@RequestParam(required = false) Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = userService.getAllComplianceDats(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    /*
    This api for create compliance of petrol pump
     */
    @PutMapping("/editcompliance")
    public ResponseEntity<?> editCompliance(@RequestPart String dailyComplianceData, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String, Object> response = userService.editDailyCompliance(dailyComplianceData, file);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }

    }


    /*
    This api for get all compliance  details of a petrol pump
     */
    @GetMapping("/getallcompliancedetails")
    public ResponseEntity<?> getAllComplianceDetails(@RequestParam(required = false) String date, @RequestParam Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = userService.getComplianceDetailsByDate(date,petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
        This api for add announcement  details of a petrol pump
    */
    @PostMapping("/createannouncement")
    public ResponseEntity<?> createAnnouncement(@RequestBody AnnouncementInput announcementInput){
        try {
            Map<String, Object> response = userService.createAnnouncement(announcementInput);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
    This api for get admin profile details of a petrol pump
     */
    @GetMapping("/getadminprofiledetails")
    public ResponseEntity<?> getAdminProfileDetails(@RequestParam(required = false) Integer userId, Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = userService.getAdminProfileDetails(userId, petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PutMapping("/updateadminprofile")
    public ResponseEntity<?>  updateAdminProfile(@RequestPart String userData, @RequestPart(required = false) MultipartFile file) throws Exception {
        try {
            Map<String, Object> response = userService.editAdminProfile(userData, file);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
       This api for add Employee  details of a petrol pump
   */
    @PostMapping("/addemployee")
    public ResponseEntity<?> addEmployee(@RequestPart String employeedetails, @RequestPart MultipartFile profileImage, @RequestPart MultipartFile panImage, @RequestPart MultipartFile aadharImage, @RequestPart MultipartFile bankPassbookImage, @RequestPart MultipartFile policeVerificationImage){
        try {
            Map<String, Object> response = userService.addEmployee(employeedetails, profileImage, panImage, aadharImage, bankPassbookImage, policeVerificationImage);
            return ResponseEntity.ok(response);
        } catch (DataIntegrityViolationException ex) {
            log.error("Duplicate entry error: {}", ex.getMessage(), ex);
            if (ex.getMostSpecificCause().getMessage().contains("users_detail_mobile_key")) {
                return ResponseEntity.status(HttpStatus.CONFLICT) // 409 Conflict
                        .body(Collections.singletonMap(EfuelConstants.MESSAGE, "Mobile number already exists."));
            }
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, "Data integrity error occurred."));
        } catch (Exception e) {
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                        .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
       This api for remove Employee  details of a petrol pump
   */
    @DeleteMapping("/removeemployee")
    public ResponseEntity<?> removeEmployee(@RequestParam Integer employeeId){
        try {
            Map<String, Object> response = userService.removeEmployee(employeeId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
      This api for update Employee  details of a petrol pump
  */
    @PutMapping("/updateemployee")
    public ResponseEntity<?> updateEmployee(@RequestPart String employeedetails, @RequestPart MultipartFile profileImage, @RequestPart MultipartFile panImage, @RequestPart MultipartFile aadharImage, @RequestPart MultipartFile bankPassbookImage, @RequestPart MultipartFile policeVerificationImage){
        try {
            Map<String, Object> response = userService.editEmployee(employeedetails, profileImage, panImage, aadharImage, bankPassbookImage, policeVerificationImage);
            return ResponseEntity.ok(response);
        }catch (Exception e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
   This api for get all Transaction type  details of a petrol pump
    */
    @GetMapping("/getalltransactiontypedetails")
    public ResponseEntity<?> getAllTransactionTypeDetails(@RequestParam Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = userService.getAllAcceptedTransactionType(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
      This api for active and deactivate transaction type of petrol pump
  */
    @PutMapping("/activeanddeactivetransactiontype")
    public ResponseEntity<?> activeAndDeactivateTransactionType(@RequestParam Integer id, @RequestParam Boolean isActive){
        try {
            Map<String, Object> response = userService.activeOrInactiveTransactionType(id, isActive);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.TRANSACTION_TYPE_NOT_FOUND_FOR_THIS_ID)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(YOUR_GIVEN_STATUS_AND_EXISTING_STATUS_IS_SAME_PLEASE_PROVIDE_DIFFERENT_STATUS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
   This api for get Dgfuel and Expense status of a petrol pump
    */
    @GetMapping("/getdgfuelandexpense")
    public ResponseEntity<?> getDgFuelAndExpenseStatus(@RequestParam Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = userService.getDgFuelAndExpenseStatus(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
     This api for active and deactivate admin approvals of petrol pump
 */
    @PutMapping("/activeanddeactiveadminapproval")
    public ResponseEntity<?> activeAndDeactivateDgFuelAndExpenseStatus(@RequestParam Integer id, @RequestParam Boolean isActive){
        try {
            Map<String, Object> response = userService.activeOrInactiveDgFuelAndExpenseStatus(id, isActive);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.ADMIN_APPROVAL_NOT_FOUND_FOR_THIS_ID)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(YOUR_GIVEN_STATUS_AND_EXISTING_STATUS_IS_SAME_PLEASE_PROVIDE_DIFFERENT_STATUS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
   This api for active and deactivate admin approvals of petrol pump
*/
    @PutMapping("/notificationsettings")
    public ResponseEntity<?> notificationSetting(@RequestParam Integer petrolPumpId, @RequestParam String notificationType){
        try {
            Map<String, Object> response = userService.notificationSettingsForDensityRegister(petrolPumpId, notificationType);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.PETROL_PUMP_NOT_FOUND_FOR_THIS_ID)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(YOUR_GIVEN_NOTIFICATION_TYPE_AND_EXISTING_NOTIFICATION_TYPE_IS_SAME_PLEASE_PROVIDE_DIFFERENT_NOTIFICATION_TYPE)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
   This api for get customer profile Details of a petrol pump
    */
    @GetMapping("/getcustomerprofile")
    public ResponseEntity<?> getCustomerProfileDetails(@RequestParam Integer petrolPumpId, @RequestParam Integer customerId) throws Exception {
        try {
            Map<String, Object> response = userService.getCustomerProfileDetails(petrolPumpId, customerId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CUSTOMER_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
    This api delete customer profile Details of a petrol pump
   */
    @DeleteMapping("/deletecustomer")
    public ResponseEntity<?> deleteCustomerProfileDetails(@RequestParam Integer customerId) throws Exception {
        try {
            Map<String, Object> response = userService.deleteCreditCustomer(customerId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.CUSTOMER_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/fuelpricedetails")
    public ResponseEntity<List<FuelPriceResponse>> getFuelTypesAndPricesByPump(
            @RequestParam Integer petrolPumpId) {

        List<FuelPriceResponse> fuelDetails = petrolPumpService.getFuelTypesAndPricesByPump(petrolPumpId);
        return ResponseEntity.ok(fuelDetails);
    }



    /*
   This api raise a update request for fuel price of a petrol pump
  */
    @PutMapping("/updatefuelprice")
    public ResponseEntity<?> updateFuelPrice(@RequestBody List<FuelPriceInput> fuelPriceInputs) {
        try {
            Map<String, Object> response = petrolPumpService.updateFuelPrice(fuelPriceInputs);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                        .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    /*
    This api approved or reject update request for fuel price of a petrol pump
    */
    @PutMapping("/approveorrejectfuelprice")
    public ResponseEntity<?> approveOrRejectUpdateFuelPrice(@RequestParam Integer id , @RequestParam String status, @RequestParam(required = false) String remark) throws Exception {
        try {
            Map<String, Object> response = petrolPumpService.approveOrRejectFuelPriceRequest(id, status, remark);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    /*
   This api for get all fuel type Details of a petrol pump
    */
    @GetMapping("/getallfueltype")
    public ResponseEntity<?> getAllFuelType(@RequestParam Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = petrolPumpService.getAllFuelTypeOfPetrolPump(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
    This api is for update seller margin for fuel price of a petrol pump
    */
    @PutMapping("/updatesellermargine")
    public ResponseEntity<?> updateSellerMargin(@RequestBody List<SellerMarginInput> sellerMarginInputs) throws Exception {
        try {
            Map<String, Object> response = petrolPumpService.updatedSellerMargin(sellerMarginInputs);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @GetMapping("/sendall")
    public ResponseEntity<List<NotificationResponse>> sendAllNotifications(
            @RequestParam Integer userId,
            @RequestParam Integer petrolPumpId) {
        List<NotificationResponse> response = userService.sendAllNotifications(userId, petrolPumpId);
        return ResponseEntity.ok(response);
    }

    @PutMapping("/markselectedread")
    public ResponseEntity<Map<String, String>> markSelectedNotificationsAsRead(
            @RequestParam Integer userId,
            @RequestParam Integer petrolPumpId,
            @RequestParam List<Integer> notificationIds) {

        String result = userService.markSelectedNotificationsAsRead(userId, petrolPumpId, notificationIds);
        return ResponseEntity.ok(Map.of("message", result));
    }

    /*
    This api is for update customer attendance profile picture of a petrol pump
    */
    @PutMapping("/updateCustomerAttendanceProfilePic")
    public ResponseEntity<?> updateCustomerAttendanceProfilePic(@RequestPart String userData, MultipartFile file) throws Exception {
        try {
            Map<String, Object> response = userService.editCustomerAttendanceProfilePic(userData, file);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PutMapping("/updatePassword")
    public ResponseEntity<?> updatePassword(@RequestBody PasswordInput passwordInput) throws Exception {
        try {
            Map<String, Object> response = userService.updatePassword(passwordInput);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.USER_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }




    @PostMapping("/renewSubscription")
    public ResponseEntity<?> renewSubscription(@RequestBody SubscriptionDetailsInput subscriptionDetailsInput) {
        try {
            Map<String, Object> response = userService.reNewSubscription(subscriptionDetailsInput);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    // Controller method for getting all pending subscription approvals
    @GetMapping("/subscriptions/pendingApprovals")
    public ResponseEntity<?> getAllPendingSubscriptionApproval() {
        try {
            Map<String, Object> response = userService.getAllPendingSubscriptionApproval();
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            log.error("Error in getAllPendingSubscriptionApproval controller: {}", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Failed to fetch pending subscription approvals", "status", "error"));
        }
    }

    @GetMapping("/customerattendancelist")
    public ResponseEntity<?> getCustomerAttendant(@RequestParam Integer petrolPumpId) {
        try {
            List<AttendantListResponse> attendants = petrolPumpService.getCustomerAttendantsByPumpId(petrolPumpId);
            if (attendants.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Collections.singletonMap("message", "No customer attendants found."));
            }
            return ResponseEntity.ok(attendants);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("message", "Failed to fetch attendants"));
        }
    }


    @GetMapping("/managerlist")
    public ResponseEntity<?> getManager(@RequestParam Integer petrolPumpId) {
        try {
            List<AttendantListResponse> attendants = petrolPumpService.getManagerByPumpId(petrolPumpId);
            if (attendants.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Collections.singletonMap("message", "No customer attendants found."));
            }
            return ResponseEntity.ok(attendants);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("message", "Failed to fetch attendants"));
        }
    }



    @PutMapping("/subscription/approve")
    public ResponseEntity<?> approveSubscription(@RequestBody SubscriptionDetailsInput subscriptionDetailsInput) {
        try {
            Map<String, Object> response = userService.approveSubscription(subscriptionDetailsInput);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.SUBSCRIPTION_REQUEST_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.USER_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.SUBSCRIPTION_DETAILS_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/booleanapprovedrequest")
    public ResponseEntity<?> getCreditRequest(
            @RequestParam Integer petrolPumpId,
            @RequestParam Integer userId) {

        try {
            CreditRequestResponse response = userService.getCreditRequest(petrolPumpId, userId);

            return ResponseEntity.ok(response);

        } catch (NoSuchElementException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap("message", "No credit requests found."));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Collections.singletonMap("error", e.getMessage()));
        }
    }

//    @PostMapping("/logout")
//    public ResponseEntity<Map<String, Object>> logout(Authentication authentication) {
//        try {
//            if (authentication != null && authentication.isAuthenticated()) {
//                String username = authentication.getName();
//                log.info("Attempting logout for user: {}", username);
//
//                Optional<User> optionalUser = userRepository.findByEmailIdIgnoreCaseOrMobile(username, username);
//
//                if (optionalUser.isPresent()) {
//                    User user = optionalUser.get();
//                    userRepository.save(user);
//                    log.info("Device ID cleared for user: {}", user.getId());
//                } else {
//                    log.warn("User not found during logout: {}", username);
//                }
//            } else {
//                log.warn("Authentication is null or not authenticated");
//            }
//
//            SecurityContextHolder.clearContext();
//
//            return ResponseEntity.ok(Map.of(
//                    EfuelConstants.MESSAGE, "User logged out successfully",
//                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
//            ));
//        } catch (Exception e) {
//            log.error("Error occurred during logout: {}", e.getMessage(), e);
//            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of(
//                    EfuelConstants.MESSAGE, "Logout failed",
//                    EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
//            ));
//        }
//    }

    @PostMapping("/logout")
    public ResponseEntity<Map<String, Object>> logout(Authentication authentication) {
        try {
            if (authentication != null && authentication.isAuthenticated()) {
                String username = authentication.getName();
                log.info("Attempting logout for user: {}", username);
                // No DB update, just clear context

                User user = userRepository.findByEmailIdOrMobile(username).orElse(null);
                if (user != null) {
                    user.setIsLogin(false); // Mark inactive
                    userRepository.save(user);
                }
            } else {
                log.warn("Authentication is null or not authenticated");
            }

            // Clear security context to logout user session
            SecurityContextHolder.clearContext();

            return ResponseEntity.ok(Map.of(
                    EfuelConstants.MESSAGE, "User logged out successfully",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            ));
        } catch (Exception e) {
            log.error("Error occurred during logout: {}", e.getMessage(), e);
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of(
                    EfuelConstants.MESSAGE, "Logout failed",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR
            ));
        }
    }


    @GetMapping("/getAllTankAndFuelTypes")
    public ResponseEntity<?> getAllTanksAndFuelTypes(@RequestParam Integer petrolPumpId) throws Exception {
        try {
            Map<String, Object> response = tankService.getAllTanksAndFuelTypes(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        }
    }



}
