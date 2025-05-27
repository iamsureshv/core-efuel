package com.efuel.repository;

import com.efuel.model.AuditReportsTypes;
import com.efuel.model.CustomAuditReportType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CustomAuditTypeNameRepository extends JpaRepository<CustomAuditReportType, Integer> {

    @Query("SELECT c.reportName FROM CustomAuditReportType c WHERE c.petrolPumpId = :petrolPumpId")
    List<String> findReportNameByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    boolean existsByReportNameAndPetrolPumpId(String auditType, Integer petrolPumpId);

    CustomAuditReportType findByPetrolPumpIdAndReportName(Integer petrolPumpId, String auditReportType);
}
