package com.efuel.repository;

import com.efuel.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Integer> {

	Optional<User> findByFullName(String fullName);

	Optional<User> findFirstByEmailId(String createdByEmailId);

	Optional<User> findByEmailId(String createdByEmailId);

	@Query("SELECT u FROM User u WHERE u.emailId = :emailOrMobile OR u.mobile = :emailOrMobile")
	Optional<User> findByEmailIdOrMobile(String emailOrMobile);

	@Query(value = "SELECT u.id, u.email_id, u.full_name, u.mobile, u.company_name, "
			+ "u.address, u.profile_picture, u.gender, u.status, r.role_name " + "FROM users_detail u "
			+ "JOIN roles r ON u.role_id = r.id " + "LEFT JOIN petrol_pump_employee pe ON pe.employee_id = u.id "
			+ "WHERE pe.petrol_pump_id = :petrolPumpId", nativeQuery = true)
	List<Object[]> getRawEmployeeData(@Param("petrolPumpId") Integer petrolPumpId);

	@Query("SELECT u.mobile FROM User u WHERE u.mobile IN :mobiles")
	List<String> findExistingMobiles(@Param("mobiles") List<String> mobiles);

	@Query("SELECT u.emailId FROM User u WHERE u.emailId IN :emails")
	List<String> findExistingEmails(@Param("emails") List<String> emails);

	Optional<User> findByEmailIdOrMobile(String emailId, String mobile);
}
