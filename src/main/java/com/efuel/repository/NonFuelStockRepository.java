package com.efuel.repository;

import com.efuel.model.NonFuelStock;
import com.efuel.response.NonFuelStockResponse;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface NonFuelStockRepository extends JpaRepository<NonFuelStock, Integer> {


    @Query("Select new com.efuel.response.NonFuelStockResponse(n.id, n.productCategory, n.productType, n.productName, n.quantity, n.expiryDay, n.price) " +
            "from NonFuelStock n " +
            "where n.petrolPumpId = :petrolPumpId and n.status = 'ACTIVE'")
    List<NonFuelStockResponse> getAllNonFuelStock(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("""
            SELECT n FROM NonFuelStock n
            WHERE n.productName = :productName AND n.petrolPumpId = :petrolPumpId AND n.status = 'ACTIVE'
            """)
    NonFuelStock findByProductNameAndPetrolPumpId(String productName, Integer petrolPumpId);


    @Query("SELECT n FROM NonFuelStock n WHERE n.productCategory = :category AND n.productType = :type AND n.productName = :name AND n.petrolPumpId = :pumpId AND n.status = 'ACTIVE'")
    Optional<NonFuelStock> findByProductCategoryAndProductTypeAndProductNameAndPetrolPumpId(
            @Param("category") String productCategory,
            @Param("type") String productType,
            @Param("name") String productName,
            @Param("pumpId") Integer petrolPumpId
    );

    @Query(value = """
        SELECT * FROM non_fuel_stock
        WHERE
            to_date(expiry_day, 'DD-MM-YYYY') BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '10 days'
            AND status = 'ACTIVE'
    """, nativeQuery = true)
    List<NonFuelStock> findExpiringStocksInNext10Days();


    @Modifying
    @Transactional
    @Query("UPDATE NonFuelStock n SET n.productName = :newValue WHERE n.petrolPumpId = :pumpId AND n.productName = :oldValue")
    void updateProductName(@Param("pumpId") Integer pumpId,
                           @Param("oldValue") String oldValue,
                           @Param("newValue") String newValue);

    @Modifying
    @Transactional
    @Query("UPDATE NonFuelStock n SET n.productCategory = :newValue WHERE n.petrolPumpId = :pumpId AND n.productCategory = :oldValue")
    void updateProductCategory(@Param("pumpId") Integer pumpId,
                               @Param("oldValue") String oldValue,
                               @Param("newValue") String newValue);

    @Modifying
    @Transactional
    @Query("UPDATE NonFuelStock n SET n.productType = :newValue WHERE n.petrolPumpId = :pumpId AND n.productType = :oldValue")
    void updateProductType(@Param("pumpId") Integer pumpId,
                           @Param("oldValue") String oldValue,
                           @Param("newValue") String newValue);

    List<NonFuelStock> findByPetrolPumpIdAndProductNameInAndProductCategoryInAndProductTypeIn(
            Integer petrolPumpId, List<String> productNames, List<String> productCategories, List<String> productTypes);

    List<NonFuelStock> findByPetrolPumpId(Integer petrolPumpId);
}
