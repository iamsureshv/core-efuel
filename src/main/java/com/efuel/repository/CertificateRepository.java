package com.efuel.repository;

import com.efuel.model.Certificate;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CertificateRepository extends JpaRepository<Certificate, Integer> {

    List<Certificate> findByPetrolPumpId(Integer petrolPumpId);

    @Query("""
    SELECT c FROM Certificate c
    WHERE LOWER(c.certificateName) = LOWER(:certificateName)
      AND c.petrolPumpId = :petrolPumpId
    """)
    Certificate findByCertificateNameAndPetrolPumpId(String certificateName, Integer petrolPumpId);
}
