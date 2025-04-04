//package com.efuel.repository;
//
//import java.util.List;
//import java.util.Optional;
//import org.springframework.data.jpa.repository.JpaRepository;
//import org.springframework.data.jpa.repository.Query;
//import org.springframework.data.repository.query.Param;
//import org.springframework.stereotype.Repository;
//
//import com.efuel.model.Role;
//import com.efuel.model.RoleMaster;
//
//@Repository
//public interface RoleMasterRepository extends JpaRepository<RoleMaster, Integer> {
//	List<RoleMaster> findByUserId(Integer userId);
//
//	@Query(value = "select role from RoleMaster role where role.userId=:id")
//	Optional<RoleMaster> findByRolenameUsingUserId(@Param("id") Integer userId);
//
//	 @Query("select r from Role r join RoleMaster rm on r.id = rm.roleId where rm.userId = :userId")
//	    List<Role> findRolesByUserId(@Param("userId") Integer userId);
//
//	@Query("Delete from RoleMaster rm where rm.userId=:uId")
//	void deleteRoleMasterByUserId(@Param("uId") Long uId);
//
//	@Query("select rm from RoleMaster rm where rm.userId=:userId")
//	Optional<RoleMaster> findRoleMasterUsingUserId(@Param("userId") Integer userId);
//
//	@Query("select rm from RoleMaster rm join fetch rm.user usr where usr.emailId=:emailId")
//	List<RoleMaster> findRoleMasterUsingUserEmail(@Param("emailId") String emailId);
//
//	@Query("select rm from RoleMaster rm join fetch rm.user usr where usr.userName=:userName")
//	List<RoleMaster> findRoleMasterUsingUserName(@Param("userName") String userName);
//
//	@Query("select rm from RoleMaster rm join fetch rm.user usr where usr.approveStatus='USER_APPROVAL_PENDING_FROM_ADMIN' "
//			+ " and usr.apartmentId=:apartmentId")
//	List<RoleMaster> findAllWaitingPeopleForApprove(Integer apartmentId);
//
//	@Query("select rm from RoleMaster rm join fetch rm.user usr join fetch rm.roles rol where usr.id=:userId and rol.roleName=:roleName ")
//	RoleMaster findByuserIdAndRoleName(Integer userId, String roleName);
//
//	@Query("select rm from RoleMaster rm where rm.userId=:id")
//	List<RoleMaster> findRoleMasterUsingId(Integer id);
//
//	@Query(value = "SELECT rm FROM RoleMaster rm JOIN rm.roles r WHERE r.roleName not in( 'ROLE_ADMIN' )"
//			+ "and rm.user.apartmentId=:apartmentId")
//	List<RoleMaster> getAllUserExceptAdmin(Integer apartmentId);
//}
