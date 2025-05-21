package com.efuel.repository;

import com.efuel.model.AdminApprovals;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AdminApprovalsRepository extends JpaRepository<AdminApprovals,Integer> {

    List<AdminApprovals> findByPetrolPumpIdOrderByIdAsc(Integer petrolPumpId);
}
