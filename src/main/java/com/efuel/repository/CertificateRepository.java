package com.efuel.repository;

import com.efuel.model.Certificate;
import com.efuel.response.CertificateResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CertificateRepository extends JpaRepository<Certificate, Integer> {

    List<Certificate> findByPetrolPumpId(Integer petrolPumpId);

    Certificate findByCertificateNameAndPetrolPumpId(String certificateName, Integer petrolPumpId);
}
