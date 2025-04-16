package com.efuel.repository;

import com.efuel.model.NonFuelStock;
import com.efuel.response.NonFuelStockResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface NonFuelStockRepository extends JpaRepository<NonFuelStock, Integer> {


    @Query("Select new com.efuel.response.NonFuelStockResponse(n.id, n.productCategory, n.productType, n.productName, n.quantity, n.expiryDay, n.price) " +
            "from NonFuelStock n " +
            "where n.petrolPumpId = :petrolPumpId and Lower(n.status) = 'active'")
    List<NonFuelStockResponse> getAllNonFuelStock(@Param("petrolPumpId") Integer petrolPumpId);


    NonFuelStock findByProductNameAndPetrolPumpId(String productName, Integer petrolPumpId);
}
