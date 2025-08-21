package com.efuel.repository;

import com.efuel.model.AdminApprovals;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface AdminApprovalsRepository extends JpaRepository<AdminApprovals,Integer> {

    List<AdminApprovals> findByPetrolPumpIdOrderByIdAsc(Integer petrolPumpId);

    List<AdminApprovals> findByPetrolPumpIdAndApproveMandatoryIn(Integer petrolPumpId, List<String> approveMandatoryList);

    Optional<AdminApprovals> findByPetrolPumpIdAndApproveMandatory(Integer petrolPumpId, String approveMandatory);

    Optional<AdminApprovals> findByPetrolPumpIdAndApproveMandatoryAndIsActiveTrue(
            Integer petrolPumpId,
            String approveMandatory
    );
}
