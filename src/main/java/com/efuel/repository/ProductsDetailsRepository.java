package com.efuel.repository;

import com.efuel.model.ProductsDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface ProductsDetailsRepository extends JpaRepository<ProductsDetails,Integer> {
    List<ProductsDetails> findByProductCategory(String category);

    boolean existsByPetrolPumpIdAndProductCategoryAndProductTypeAndProductName(Integer petrolPumpId, String productCategory, String productType, String productName);

    List<ProductsDetails> findByProductCategoryAndPetrolPumpId(String productCategory, Integer petrolPumpId);

    ProductsDetails findByPetrolPumpIdAndProductCategoryAndProductTypeAndProductName(Integer petrolPumpId, String productcategory, String producttype, String productname);



    @Modifying
    @Query("UPDATE ProductsDetails p SET p.productCategory = :newValue WHERE p.productCategory = :oldValue AND p.petrolPumpId = :pumpId")
    void updateProductCategory(@Param("pumpId") Integer pumpId, @Param("oldValue") String oldValue, @Param("newValue") String newValue);

    @Modifying
    @Query("UPDATE ProductsDetails p SET p.productType = :newValue WHERE p.productType = :oldValue AND p.petrolPumpId = :pumpId")
    void updateProductType(@Param("pumpId") Integer pumpId, @Param("oldValue") String oldValue, @Param("newValue") String newValue);

    @Modifying
    @Query("UPDATE ProductsDetails p SET p.productName = :newValue WHERE p.productName = :oldValue AND p.petrolPumpId = :pumpId")
    void updateProductName(@Param("pumpId") Integer pumpId, @Param("oldValue") String oldValue, @Param("newValue") String newValue);

    @Modifying
    @Query("DELETE FROM ProductsDetails p WHERE p.productCategory = :value AND p.petrolPumpId = :pumpId")
    void deleteByProductCategoryAndPetrolPumpId(@Param("value") String value, @Param("pumpId") Integer pumpId);

    @Modifying
    @Query("DELETE FROM ProductsDetails p WHERE p.productType = :value AND p.petrolPumpId = :pumpId")
    void deleteByProductTypeAndPetrolPumpId(@Param("value") String value, @Param("pumpId") Integer pumpId);

    @Modifying
    @Query("DELETE FROM ProductsDetails p WHERE p.productName = :value AND p.petrolPumpId = :pumpId")
    void deleteByProductNameAndPetrolPumpId(@Param("value") String value, @Param("pumpId") Integer pumpId);

    boolean existsByPetrolPumpIdAndProductCategoryIgnoreCaseAndProductTypeIgnoreCaseAndProductNameIgnoreCase(
            Integer petrolPumpId, String category, String type, String name);

    boolean existsByPetrolPumpIdAndProductCategoryIgnoreCase(Integer pumpId, String category);

    boolean existsByPetrolPumpIdAndProductTypeIgnoreCase(Integer pumpId, String type);

    boolean existsByPetrolPumpIdAndProductNameIgnoreCase(Integer pumpId, String name);

    List<ProductsDetails> findByPetrolPumpId(Integer petrolPumpId);
}
