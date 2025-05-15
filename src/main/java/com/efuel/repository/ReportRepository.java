package com.efuel.repository;

import com.efuel.model.CSOReport;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.time.LocalDate;
import java.util.List;

public interface ReportRepository extends JpaRepository<CSOReport,Integer> {
    List<CSOReport> findByFromDateAndToDate(String fromDate, String toDate);

    List<CSOReport> findBySerialNo(String serialNo);


    @Query("SELECT r FROM CSOReport r WHERE TO_DATE(r.fromDate, 'DD/MM/YYYY') >= TO_DATE(:fromDate, 'DD/MM/YYYY') AND TO_DATE(r.toDate, 'DD/MM/YYYY') <= TO_DATE(:toDate, 'DD/MM/YYYY')")
    List<CSOReport> findReportsByDateRange(String fromDate, String toDate);


}
