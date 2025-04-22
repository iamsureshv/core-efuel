package com.efuel.repository;

import com.efuel.model.Dip;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface DipRepository extends JpaRepository<Dip, Integer> {
    List<Dip> findBySaleId(Integer saleId);
}
