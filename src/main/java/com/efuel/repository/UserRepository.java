package com.efuel.repository;


import com.efuel.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Integer> {

    Optional<User> findByFullName(String fullName);


    Optional<User> findFirstByEmailId(String createdByEmailId);

    Optional<User> findByEmailId(String createdByEmailId);
}
