package com.efuel.repository;

import com.efuel.model.Sale;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.Optional;

public interface SaleRepository extends JpaRepository<Sale,Integer> {
    Optional<Sale> findByIdAndSaleDate(Integer id, String saleDate);
}
