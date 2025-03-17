package com.efuel.repository;

import com.efuel.model.Customer;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CustomerRepository extends JpaRepository<Customer,Integer> {
    List<Customer> findByNameContainingIgnoreCase(String name);

    List<Customer> findByCompanyNameContainingIgnoreCase(String companyName);

    List<Customer> findByNameContainingIgnoreCaseOrCompanyNameContainingIgnoreCase(String name, String name1);

    Optional<Customer> findByCompanyName(String companyName);

    Optional<Customer> findByPhoneNumber(String phoneNumber);
}
