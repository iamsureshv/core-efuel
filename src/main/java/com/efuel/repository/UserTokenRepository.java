//package com.efuel.repository;
//
//import org.springframework.data.jpa.repository.JpaRepository;
//import org.springframework.data.jpa.repository.Query;
//import org.springframework.stereotype.Repository;
//
//import com.efuel.model.UserToken;
//
//
//@Repository
//public interface UserTokenRepository extends JpaRepository<UserToken, Integer> {
//	@Query(value = "select ut from UserToken ut where ut.userId=:userId")
//	public UserToken findByUserId(Integer userId);
//
//}
