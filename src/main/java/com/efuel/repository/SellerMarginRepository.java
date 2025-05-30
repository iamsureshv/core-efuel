package com.efuel.repository;

import com.efuel.model.SellerMargin;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SellerMarginRepository extends JpaRepository<SellerMargin,Integer> {

    List<SellerMargin> findByPetrolPumpId(Integer petrolPumpId);
}
