package com.efuel.repository;

import com.efuel.model.CSOReport;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ReportRepository extends JpaRepository<CSOReport,Integer> {
    List<CSOReport> findByFromDateAndToDate(String fromDate, String toDate);

    List<CSOReport> findBySerialNo(String serialNo);
}
