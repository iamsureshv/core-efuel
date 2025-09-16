package com.efuel.repository;

import com.efuel.model.ProductDetails;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface ProductRepository extends JpaRepository<ProductDetails,Integer> {

    @Query("SELECT p FROM ProductDetails p WHERE (:petrolPumpId IS NULL OR p.petrolPumpId = :petrolPumpId) AND p.soldDate = :soldDate ")
    List<ProductDetails> getByPetrolPumpIdAndSoldDate(Integer petrolPumpId, String soldDate);

    @Query("SELECT p.productType, SUM(p.price), EXTRACT(MONTH FROM TO_TIMESTAMP(p.soldDate, 'DD-MM-YYYY HH24:MI')) " +
            "FROM ProductDetails p " +
            "WHERE p.petrolPumpId = :petrolPumpId AND TO_TIMESTAMP(p.soldDate, 'DD-MM-YYYY HH24:MI') >= :startDate " +
            "GROUP BY p.productType, EXTRACT(MONTH FROM TO_TIMESTAMP(p.soldDate, 'DD-MM-YYYY HH24:MI'))")
    List<Object[]> fetchProductDetailsSalesSummary(@Param("petrolPumpId") Integer petrolPumpId,
                                                   @Param("startDate") LocalDateTime startDate);

    List<ProductDetails> findByPetrolPumpId(Integer petrolPumpId);
}
