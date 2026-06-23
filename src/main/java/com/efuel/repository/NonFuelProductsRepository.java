package com.efuel.repository;

import com.efuel.model.NonFuelProducts;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface NonFuelProductsRepository extends JpaRepository<NonFuelProducts, Integer> {
	@Query("SELECT p FROM NonFuelProducts p WHERE LOWER(p.productCategory) = LOWER(:category)")
	List<NonFuelProducts> findByProductCategoryIgnoreCase(@Param("category") String category);

	@Query(value = """
			    SELECT EXISTS (
			        SELECT 1 FROM non_fuel_products
			        WHERE TRIM(SPLIT_PART(product_category, '#', 1)) ILIKE TRIM(:value)
			    )
			""", nativeQuery = true)
	boolean existsSanitizedProductCategory(@Param("value") String value);

	@Query(value = """
			    SELECT EXISTS (
			        SELECT 1 FROM non_fuel_products
			        WHERE TRIM(SPLIT_PART(product_type, '#', 1)) ILIKE TRIM(:value)
			    )
			""", nativeQuery = true)
	boolean existsSanitizedProductType(@Param("value") String value);

	@Query(value = """
			    SELECT EXISTS (
			        SELECT 1 FROM non_fuel_products
			        WHERE TRIM(SPLIT_PART(product_name, '#', 1)) ILIKE TRIM(:value)
			    )
			""", nativeQuery = true)
	boolean existsSanitizedProductName(@Param("value") String value);

}
