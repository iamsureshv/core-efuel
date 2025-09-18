package com.efuel.repository;

import com.efuel.model.CSOReport;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;

public interface ReportRepository extends JpaRepository<CSOReport,Integer> {

    @Query("SELECT c FROM CSOReport c WHERE c.petrolPumpId = :petrolPumpId AND c.fromDate BETWEEN :startDate AND :endDate")
    List<CSOReport> findByPetrolPumpIdAndFromDateBetween(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("startDate") String startDate,
            @Param("endDate") String endDate
    );


    List<CSOReport> findBySerialNo(String serialNo);


//    @Query("SELECT r FROM CSOReport r WHERE TO_DATE(r.fromDate, 'DD/MM/YYYY') >= TO_DATE(:fromDate, 'DD/MM/YYYY') AND TO_DATE(r.toDate, 'DD/MM/YYYY') <= TO_DATE(:toDate, 'DD/MM/YYYY')")
//    List<CSOReport> findReportsByDateRange(String fromDate, String toDate, Integer petrolPumpId);

    @Query(value = "SELECT r.* FROM cso_report r " +
            "JOIN report_petrol_pump rp ON r.id = rp.report_id " +
            "WHERE rp.petrol_pump_id = :petrolPumpId " +
            "AND TO_DATE(r.from_date, 'DD/MM/YYYY') >= TO_DATE(:fromDate, 'DD/MM/YYYY') " +
            "AND TO_DATE(r.to_date, 'DD/MM/YYYY') <= TO_DATE(:toDate, 'DD/MM/YYYY')",
            nativeQuery = true)
    List<CSOReport> findReportsByDateRange(@Param("fromDate") String fromDate,
                                           @Param("toDate") String toDate,
                                           @Param("petrolPumpId") Integer petrolPumpId);


    @Query("Select r from CSOReport r " +
            "LEFT JOIN ReportPetrolPump rp ON r.id = rp.reportId " +
            "WHERE rp.petrolPumpId = :petrolPumpId ")
    List<CSOReport> findByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);



    @Query(value = "SELECT * FROM cso_report r " +
            "WHERE r.petrol_pump_id = :petrolPumpId " +
            "AND EXTRACT(MONTH FROM TO_DATE(r.from_date, 'DD/MM/YYYY')) = :month " +
            "AND EXTRACT(YEAR FROM TO_DATE(r.from_date, 'DD/MM/YYYY')) = :year",
            nativeQuery = true)
    List<CSOReport> findByPetrolPumpIdAndMonthAndYear(@Param("petrolPumpId") Integer petrolPumpId,
                                                      @Param("month") int month,
                                                      @Param("year") int year);


}
