package com.efuel.repository;

import com.efuel.model.NonFuelProducts;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface NonFuelProductsRepository extends JpaRepository<NonFuelProducts , Integer> {
    @Query("SELECT p FROM NonFuelProducts p WHERE LOWER(p.productCategory) = LOWER(:category)")
    List<NonFuelProducts> findByProductCategoryIgnoreCase(@Param("category") String category);

}
