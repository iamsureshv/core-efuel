package com.efuel.repository;

import com.efuel.model.NozzleReading;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface NozzleReadingRepository extends JpaRepository<NozzleReading, Integer> {
}
