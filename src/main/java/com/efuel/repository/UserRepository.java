package com.efuel.repository;

import com.efuel.model.User;
import com.efuel.response.AttendantListResponse;
import com.efuel.response.EmployeeResponse;
import com.efuel.response.UserPetrolPumpIdResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.Set;

public interface UserRepository extends JpaRepository<User, Integer> {

	Optional<User> findByFullName(String fullName);


	Optional<User> findByEmailId(String emailId);

//	@Query(value = "SELECT u.id, u.email_id, u.full_name, u.mobile, u.company_name, "
//			+ "u.address, u.profile_picture, u.gender, u.status, r.role_name " + "FROM users_detail u "
//			+ "JOIN roles r ON u.role_id = r.id " + "LEFT JOIN petrol_pump_employee pe ON pe.employee_id = u.id "
//			+ "WHERE pe.petrol_pump_id = :petrolPumpId", nativeQuery = true)
//	List<Object[]> getRawEmployeeData(@Param("petrolPumpId") Integer petrolPumpId);

	@Query("SELECT u.mobile FROM User u WHERE u.mobile IN :mobiles")
	List<String> findExistingMobiles(@Param("mobiles") List<String> mobiles);

	@Query("SELECT u.emailId FROM User u WHERE u.emailId IN :emails")
	List<String> findExistingEmails(@Param("emails") List<String> emails);

	Optional<User> findByEmailIdIgnoreCaseOrMobile(String emailId, String mobile);

//	@Query("Select new com.efuel.response.EmployeeResponse(u.id, u.fullName, u.profilePicture, u.designation, s.status) " +
//			"FROM User u " +
//			"Left join PetrolPumpEmployee pe on pe.employeeId = u.id " +
//			"Left join Shift s on s.user.id = u.id " +
//			"WHERE pe.petrolPumpId = :petrolPumpId AND s.shiftDate = :todayDate")
//	List<EmployeeResponse> getAllEmployeeByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId, @Param("todayDate") String todayDate);

//	@Query("""
//    SELECT new com.efuel.response.EmployeeResponse(
//        u.id,
//        u.fullName,
//        u.emailId,
//        u.profilePicture,
//        u.designation,
//        u.mobile,
//        u.secondaryContact,
//        u.bloodGroup,
//        u.dateOfJoining,
//        null,
//        CASE
//            WHEN s.status = 'Ongoing' THEN 'InShift'
//            WHEN s.id IS NOT NULL THEN 'OffShift'
//            ELSE 'OffShift'
//        END,
//        null,
//        null,
//        null,
//        null
//    )
//    FROM User u
//    JOIN PetrolPumpEmployee pe ON pe.employeeId = u.id
//    LEFT JOIN Shift s
//      ON s.id = (
//         SELECT MAX(s2.id)
//         FROM Shift s2
//         WHERE s2.user.id = u.id
//           AND s2.shiftDate = :todayDate
//           AND s2.petrolPumpId = :petrolPumpId
//      )
//    WHERE pe.petrolPumpId = :petrolPumpId
//      AND TRIM(UPPER(u.status)) = 'ACTIVE'
//      AND u.role.id IN (1, 2)
//      Order BY u.fullName ASC
//""")
//	List<EmployeeResponse> getAllEmployeeByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId, @Param("todayDate") String todayDate);


    @Query("""
    SELECT new com.efuel.response.EmployeeResponse(
        u.id,
        u.fullName,
        u.emailId,
        u.profilePicture,
        u.designation,
        u.mobile,
        u.secondaryContact,
        u.bloodGroup,
        u.dateOfJoining,
        null,
        CASE 
            WHEN s.status = 'Ongoing' THEN 'InShift'
            WHEN s.id IS NOT NULL THEN 'OffShift'
            ELSE 'OffShift'
        END,
        null,
        null,
        null,
        null
    )
    FROM User u
    JOIN PetrolPumpEmployee pe ON pe.employeeId = u.id
    LEFT JOIN Shift s 
      ON s.id = (
         SELECT MAX(s2.id)
         FROM Shift s2
         WHERE s2.user.id = u.id
           AND s2.petrolPumpId = :petrolPumpId
      )
    WHERE pe.petrolPumpId = :petrolPumpId 
      AND TRIM(UPPER(u.status)) = 'ACTIVE' 
      AND u.role.id IN (1, 2)
    ORDER BY u.fullName ASC
""")
    List<EmployeeResponse> getAllEmployeeByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

	@Query(value = "SELECT u.* FROM users_detail u " +
			"LEFT JOIN petrol_pump_employee pe ON pe.employee_id = u.id " +
			"WHERE u.role_id = 3 AND pe.petrol_pump_id = :petrolPumpId " +
			"AND TRIM(UPPER(u.status)) = 'ACTIVE'",
			nativeQuery = true)
	List<User> findAdminsByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

//	@Query("SELECT u FROM User u " +
//			"LEFT JOIN PetrolPumpEmployee pe ON pe.employeeId = u.id " +
//			"WHERE u.role.id = 3 AND pe.petrolPumpId = :petrolPumpId")
//	List<User> findAdminsByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);


    List<User> findByRoleId(Integer roleId);

	@Query("Select u.deviceId from User u " +
			"LEFT JOIN PetrolPumpEmployee pe ON pe.employeeId = u.id " +
			"WHERE u.role.id = :roleId AND pe.petrolPumpId = :petrolPumpId")
	List<String> findDeviceTokenByRoleId(@Param("roleId") Integer roleId, @Param("petrolPumpId") Integer petrolPumpId);



	@Query("SELECT u FROM User u " +
			"WHERE u.id IN (" +
			"  SELECT p.employeeId FROM PetrolPumpEmployee p " +
			"  WHERE p.petrolPumpId IN :petrolPumpIds" +
			") " +
			"AND u.role.id IN (1, 3) " +
			"AND u.status = 'ACTIVE' " +
			"ORDER BY u.fullName ASC")
	List<User> findAllAdminManagerByPetrolPumpIds(@Param("petrolPumpIds") Set<Integer> petrolPumpIds);

    @Query("SELECT u FROM User u " +
            "WHERE u.id IN (" +
            "  SELECT p.employeeId FROM PetrolPumpEmployee p " +
            "  WHERE p.petrolPumpId IN :petrolPumpIds" +
            ") " +
            "AND u.role.id IN (1,3) " +
            "AND u.status = 'ACTIVE' " +
            "ORDER BY u.fullName ASC")
    List<User> findAllAdminByPetrolPumpIds(@Param("petrolPumpIds") Set<Integer> petrolPumpIds);

//	@Query("SELECT u FROM User u " +
//			"JOIN PetrolPumpEmployee pe ON pe.employeeId = u.id " +
//			"WHERE u.role.id = :roleId AND pe.petrolPumpId = :petrolPumpId")
//	List<User> findByRoleIdAndPetrolPumpId(@Param("roleId") Integer roleId,
//										   @Param("petrolPumpId") Integer petrolPumpId);

	@Query(value = "SELECT u.* FROM users_detail u " +
			"JOIN petrol_pump_employee pe ON pe.employee_id = u.id " +
			"JOIN shift_details s ON s.user_id = u.id " +
			"WHERE u.role_id = :roleId " +
			"AND u.role_id <> 1 " +
			"AND pe.petrol_pump_id = :petrolPumpId " +
			"AND s.petrol_pump_id = :petrolPumpId " +
			"AND s.shift_start_time = :shiftDate " +
			"AND s.status = 'Ongoing' " +
			"AND TRIM(UPPER(u.status)) = 'ACTIVE'",
			nativeQuery = true)
	List<User> findByRoleIdAndPetrolPumpId(@Param("roleId") Integer roleId,
											 @Param("petrolPumpId") Integer petrolPumpId,
											 @Param("shiftDate") LocalDateTime shiftDate);



	User findByIdAndDeviceIdNotNull(Integer userId);

	@Query("SELECT u FROM User u WHERE u.id IN (SELECT p.employeeId FROM PetrolPumpEmployee p WHERE p.petrolPumpId = :petrolPumpId) AND u.id <> :senderId")
	List<User> findUsersByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId, @Param("senderId") Integer senderId);


	@Query("SELECT new com.efuel.response.UserPetrolPumpIdResponse(u, p.petrolPumpName, ppe.petrolPumpId, s.subscriptionEndDate) " +
			"FROM User u JOIN PetrolPumpEmployee ppe ON u.id = ppe.employeeId " +
            "JOIN PetrolPump p On p.id = ppe.petrolPumpId " +
			"JOIN SubscriptionDetails s ON s.petrolPumpId = ppe.petrolPumpId " +
			"WHERE (LOWER(u.emailId) = LOWER(:input) OR u.mobile = :input) " +
			"AND u.status = 'ACTIVE'")
	Optional<UserPetrolPumpIdResponse> findByEmailIdOrMobileWithPetrolPumpId(@Param("input") String input);

	@Query("Select u from User u " +
			"LEFT JOIN PetrolPumpEmployee pe on pe.employeeId = u.id " +
			"WHERE pe.petrolPumpId = :petrolPumpId AND u.role.id IN (1, 3) ")
    List<User> findByPetrolPumpId(Integer petrolPumpId);

	Optional<User> findByMobile(String mobile);


//	@Query("SELECT new com.efuel.response.AttendantListResponse(u.id, u.fullName) " +
//			"FROM User u " +
//			"JOIN PetrolPumpEmployee ppe ON u.id = ppe.employeeId " +
//			"WHERE ppe.petrolPumpId = :petrolPumpId AND u.role.id = 2")
    @Query("SELECT new com.efuel.response.AttendantListResponse(u.id, u.fullName) " +
        "FROM User u " +
        "JOIN PetrolPumpEmployee ppe ON u.id = ppe.employeeId " +
        "JOIN Shift s ON s.user.id = u.id " +
        "WHERE ppe.petrolPumpId = :petrolPumpId " +
        "AND u.role.id = 2 " +
        "AND s.status = 'Ongoing'")
	List<AttendantListResponse> findAttendantsByPumpId(@Param("petrolPumpId") Integer petrolPumpId);


	@Query(value = "SELECT u.* FROM users_detail u " +
			"LEFT JOIN petrol_pump_employee pe ON pe.employee_id = u.id " +
			"LEFT JOIN shift_details s ON s.user_id = u.id AND s.shift_start_time = :today AND s.status = 'Ongoing' " +
			"AND u.role_id <> 1 " +
			"WHERE u.role_id = :targetRoleId " +
			"AND (u.role_id = 3 OR (pe.petrol_pump_id = :petrolPumpId AND s.petrol_pump_id = :petrolPumpId)) " +
			"AND TRIM(UPPER(u.status)) = 'ACTIVE'",
			nativeQuery = true)
	List<User> findUsersForLeaveNotification(@Param("targetRoleId") List<Integer> targetRoleId,
											 @Param("petrolPumpId") Integer petrolPumpId,
											 @Param("today") LocalDateTime today);


    @Query(value = "SELECT u.* FROM users_detail u " +
            "WHERE u.role_id = 3 " +
            "AND TRIM(UPPER(u.status)) = 'ACTIVE' " +
            "AND EXISTS (SELECT 1 FROM petrol_pump_employee pe " +
            "             WHERE pe.employee_id = u.id " +
            "             AND pe.petrol_pump_id = :petrolPumpId)",
            nativeQuery = true)
    List<User> findAdminsForNotification(@Param("petrolPumpId") Integer petrolPumpId);


//    @Query(value = "SELECT u.* FROM users_detail u " +
//            "LEFT JOIN petrol_pump_employee pe on pe.employee_id = u.id " +
//            "WHERE u.role_id = 1 " +
//            "AND TRIM(UPPER(u.status)) = 'ACTIVE' " +
//            "AND u.petrol_pump_id = :petrolPumpId",
//            nativeQuery = true)
//    List<User> findManagersOnOngoingShift(@Param("petrolPumpId") Integer petrolPumpId);

    @Query(value = "SELECT u.* FROM users_detail u " +
            "JOIN petrol_pump_employee pe ON pe.employee_id = u.id " +
            "WHERE u.role_id = 1 " +
            "AND TRIM(UPPER(u.status)) = 'ACTIVE' " +
            "AND pe.petrol_pump_id = :petrolPumpId",
            nativeQuery = true)
    List<User> findManagersForNotification(@Param("petrolPumpId") Integer petrolPumpId);



    @Query(value = """
    SELECT u.* 
    FROM users_detail u
    LEFT JOIN petrol_pump_employee pe ON pe.employee_id = u.id
    WHERE u.role_id IN (:targetRoleIds)
      AND pe.petrol_pump_id = :petrolPumpId
      AND TRIM(UPPER(u.status)) = 'ACTIVE'
    """, nativeQuery = true)
	List<User> findByRoleIdsAndPetrolPumpId(@Param("targetRoleIds") List<Integer> targetRoleIds,
											@Param("petrolPumpId") Integer petrolPumpId);

    @Query(value = """
    SELECT u.* 
    FROM users_detail u
    LEFT JOIN petrol_pump_employee pe ON pe.employee_id = u.id
    WHERE 
        (
            (u.role_id IN (:targetRoleIds) AND u.role_id != 2)
            
            OR 
            
            (u.role_id = 2 AND u.id = :assignedToUserId)
        )
      AND pe.petrol_pump_id = :petrolPumpId
      AND TRIM(UPPER(u.status)) = 'ACTIVE'
    """, nativeQuery = true)
    List<User> findByRoleIdsAndPetrolPumpId(
            @Param("targetRoleIds") List<Integer> targetRoleIds,
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("assignedToUserId") Integer assignedToUserId
    );


    @Query("""
SELECT new com.efuel.response.UserPetrolPumpIdResponse(
    u,
    pp.petrolPumpName,
    pp.id,
    sd.subscriptionEndDate
)
FROM User u
LEFT JOIN PetrolPumpEmployee ppe ON ppe.employeeId = u.id
LEFT JOIN PetrolPump pp ON ppe.petrolPumpId = pp.id
LEFT JOIN SubscriptionDetails sd ON sd.petrolPumpId = pp.id
WHERE u.id = :userId
ORDER BY sd.subscriptionEndDate DESC
""")
	List<UserPetrolPumpIdResponse> findAllByUserIdWithPetrolPumpAndSubscription(@Param("userId") Integer userId);

	@Query(value = "SELECT COUNT(*) FROM shift_details s " +
				"WHERE s.user_id = :userId " +
				"AND s.petrol_pump_id = :petrolPumpId " +
				"AND s.status = 'Ongoing'", nativeQuery = true)
		int isUserInOngoingShift(@Param("userId") Integer userId,
								 @Param("petrolPumpId") Integer petrolPumpId);

	@Query("SELECT new com.efuel.response.AttendantListResponse(u.id, u.fullName) " +
			"FROM User u " +
			"JOIN PetrolPumpEmployee ppe ON u.id = ppe.employeeId " +
			"WHERE ppe.petrolPumpId = :petrolPumpId AND u.role.id = 1")
	List<AttendantListResponse> findManagersByPumpId(Integer petrolPumpId);

	@Query("SELECT u FROM User u WHERE u.deviceId = :deviceId AND u.isLogin = true")
	List<User> findByDeviceId(@Param("deviceId") String deviceId);

	@Query("SELECT u FROM User u WHERE (u.emailId = :username OR u.mobile = :username)")
	Optional<User> findByEmailIdOrMobile(@Param("username") String username);

	@Query("SELECT u FROM User u " +
			"WHERE u.id IN (" +
			"  SELECT p.employeeId FROM PetrolPumpEmployee p " +
			"  WHERE p.petrolPumpId = :petrolPumpId" +
			") " +
			"AND u.role.id = 1 " +
			"AND u.status = 'ACTIVE' " +
			"ORDER BY u.fullName ASC")
	List<User> findManagersByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

	boolean existsByMobile(String phone);


    @Query(value = "SELECT ppe.petrol_pump_id AS petrolPumpId, " +
            "       u.id AS userId, " +
            "       u.user_name AS userName, " +
            "       r.role_name AS roleName, " +
            "       u.role_id AS roleId, " +
            "       u.profile_picture AS image " +
            "FROM users_detail u " +
            "INNER JOIN petrol_pump_employee ppe ON ppe.employee_id = u.id " +
            "INNER JOIN role r ON u.role_id = r.id " +
            "WHERE TRIM(UPPER(u.status)) = 'ACTIVE' " +
            "  AND ppe.petrol_pump_id = :petrolPumpId " +
            "  AND u.role_id IN (:roleIds)",
            nativeQuery = true)
    List<Object[]> findUsersWithRoles(@Param("petrolPumpId") Integer petrolPumpId,
                                      @Param("roleIds") List<Integer> roleIds);



    @Query(value = "SELECT " +
            "    ppe.petrol_pump_id AS petrolPumpId, " +
            "    u.id AS userId, " +
            "    u.full_name AS userName, " +
            "    r.role_name AS roleName, " +
            "    u.role_id AS roleId, " +
            "    u.profile_picture AS image," +
            "    u.device_id As deviceId " +
            "FROM users_detail u " +
            "INNER JOIN petrol_pump_employee ppe ON ppe.employee_id = u.id " +
            "INNER JOIN roles r ON u.role_id = r.id " +
            "WHERE TRIM(UPPER(u.status)) = 'ACTIVE' " +
            "  AND ppe.petrol_pump_id = :petrolPumpId " +
            "  AND u.role_id = :roleId",
            nativeQuery = true)
    List<Object[]> findUsersByPumpAndRole(@Param("petrolPumpId") Integer petrolPumpId,
                                          @Param("roleId") Integer roleId);
}
