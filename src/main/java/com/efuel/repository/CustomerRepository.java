package com.efuel.repository;

import com.efuel.model.Customer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

public interface CustomerRepository extends JpaRepository<Customer,Integer> {
    List<Customer> findByNameContainingIgnoreCase(String name);

//    List<Customer> findByCompanyNameContainingIgnoreCase(String companyName);

    List<Customer> findByNameContainingIgnoreCaseOrCompanyNameContainingIgnoreCase(String name, String name1);

    Optional<Customer> findByCompanyName(String companyName);

    Optional<Customer> findByPhoneNumber(String phoneNumber);

    @Query("SELECT c FROM Customer c LEFT JOIN FETCH c.vehicleDetailsTables v " +
            "WHERE c.id = :customerId AND c.petrolPumpId = :petrolPumpId")
    Optional<Customer> findByCustomerIdAndPetrolPumpIdWithVehicles(@Param("customerId") Integer customerId, @Param("petrolPumpId") Integer petrolPumpId);

    @Query("Select c from Customer c where c.status = 'ACTIVE' AND c.petrolPumpId = :petrolPumpId")
    List<Customer> findAllStatusActiveCustomerByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    Optional<Customer> findByIdAndStatus(Integer customerId, String active);

    @Query("""
            SELECT c
            FROM Customer c
            WHERE c.phoneNumber = :phoneNumber
            AND c.petrolPumpId = :petrolPumpId 
            """)
    Optional<Customer> findByPhoneNumberANDPetrolPumpId(String phoneNumber, Integer petrolPumpId);

    @Query("""
    SELECT DISTINCT c FROM Customer c
    JOIN c.creditDetails cd
    WHERE cd.id IN :creditIds
    """)
    List<Customer> findAllByCreditDetailsIdsIn(List<Integer> creditIds);
}
