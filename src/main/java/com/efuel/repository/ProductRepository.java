package com.efuel.repository;

import com.efuel.model.ProductDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface ProductRepository extends JpaRepository<ProductDetails,Integer> {

    @Query("SELECT p FROM ProductDetails p WHERE (:petrolPumpId IS NULL OR p.petrolPumpId = :petrolPumpId) AND p.soldDate = :soldDate ")
    List<ProductDetails> getByPetrolPumpIdAndSoldDate(Integer petrolPumpId, String soldDate);
}
