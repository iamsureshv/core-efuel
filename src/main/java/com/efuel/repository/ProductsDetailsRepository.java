package com.efuel.repository;

import com.efuel.model.ProductsDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface ProductsDetailsRepository extends JpaRepository<ProductsDetails,Integer> {
    List<ProductsDetails> findByProductCategory(String category);
}
