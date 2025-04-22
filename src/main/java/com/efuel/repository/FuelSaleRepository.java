package com.efuel.repository;

import com.efuel.model.FuelSale;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface FuelSaleRepository extends JpaRepository<FuelSale, Integer> {
}
