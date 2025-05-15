package com.efuel.repository;

import com.efuel.model.FuelSale;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FuelSaleRepository extends JpaRepository<FuelSale, Integer> {
    @Query("SELECT fs FROM FuelSale fs WHERE fs.dispensingUnit = :dispensingUnit AND fs.date = :date")
    FuelSale findByDispensingUnitAndDate(String dispensingUnit, String date);

}
