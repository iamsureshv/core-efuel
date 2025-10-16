package com.efuel.repository;

import com.efuel.model.Audit;
import com.efuel.response.AuditResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Set;

@Repository
public interface AuditRepository extends JpaRepository<Audit, Integer> {

    @Query("SELECT a.date FROM Audit a WHERE a.petrolPumpId = :petrolPumpId AND a.auditType = :auditType")
    Set<String> findDatesByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId, @Param("auditType") String auditType);

    @Query("Select new com.efuel.response.AuditResponse(a.id, a.date, a.auditDocName, a.auditRemark, null) " +
            "From Audit a " +
            "WHERE a.petrolPumpId = :petrolPumpId AND a.date = :date AND a.auditType = :auditReportType")
    AuditResponse getAuditResponse(@Param("petrolPumpId") Integer petrolPumpId, @Param("date") String date, @Param("auditReportType") String auditReportType);

    Audit findByPetrolPumpIdAndAuditType(Integer petrolPumpId, String auditReportType);

    Audit findByPetrolPumpIdAndAuditTypeAndDate(Integer petrolPumpId, String auditType, String date);
}
