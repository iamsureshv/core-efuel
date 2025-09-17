package com.efuel.repository;

import com.efuel.model.AdvanceSalary;
import com.efuel.response.AdvanceSalaryResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.Date;
import java.util.List;
import java.util.Optional;

public interface AdvanceSalaryRepository extends JpaRepository<AdvanceSalary,Integer> {

//    @Query("SELECT a FROM AdvanceSalary a WHERE a.user.id = :userId AND FUNCTION('TO_CHAR', a.date, 'YYYY-MM-DD') = :requestedDate AND a.status = 'Pending'")
@Query("SELECT COUNT(a) > 0 FROM AdvanceSalary a " +
        "WHERE a.user.id = :userId " +
        "AND a.date = :requestedDate " +
        "AND a.status = 'Pending' " +
        "AND a.isActive = true")
boolean existsByUserIdAndDate(@Param("userId") Integer userId,
                              @Param("requestedDate") LocalDate requestedDate);


    @Query("SELECT a FROM AdvanceSalary a ORDER BY a.date DESC")
    Collection<Object> findAllOrderByDateDesc();

    Optional<AdvanceSalary> findByUserIdAndStatus(Integer userId, String pending);

    @Query("SELECT a FROM AdvanceSalary a WHERE FUNCTION('TO_CHAR', a.createdTime, 'YYYY-MM-DD') = :date AND a.petrolPumpId = :petrolPumpId AND a.status ='Approved'")
    List<AdvanceSalary> findByCreatedDate(@Param("date") String date, @Param("petrolPumpId") Integer petrolPumpId );
//@Query(value = "SELECT * FROM advanced_salary a " +
//        "WHERE TO_CHAR(a.created_time, 'YYYY-MM-DD') LIKE CONCAT(:date, '%') " +
//        "AND a.petrol_pump_id = :petrolPumpId " +
//        "AND a.status = 'Approved'", nativeQuery = true)
//    List<AdvanceSalary> findByCreatedDate(@Param("date") String date, @Param("petrolPumpId") Integer petrolPumpId);

    //from ui date will be pass in dd-MM-yyyy format but in database it is stored in yyyy-MM-dd HH:MM format
    @Query("SELECT a FROM AdvanceSalary a WHERE a.petrolPumpId = :petrolPumpId AND a.createdTime >= :start AND a.createdTime < :end AND a.status = 'Approved'")
    List<AdvanceSalary> findByPetrolPumpIdAndDate(Integer petrolPumpId, LocalDateTime start, LocalDateTime end);


    @Query("SELECT new com.efuel.response.AdvanceSalaryResponse(a.id, u.fullName, u.id, a.petrolPumpId, a.requestedAmount, a.date, a.purpose, a.status, a.remarks) " +
            "FROM AdvanceSalary a JOIN a.user u " +
            "WHERE a.petrolPumpId = :petrolPumpId AND a.createdTime BETWEEN :startDate AND :endDate")
    List<AdvanceSalaryResponse> findByPetrolPumpIdAndDateRange(@Param("petrolPumpId") Integer petrolPumpId,
                                                               @Param("startDate") LocalDateTime startDate,
                                                               @Param("endDate") LocalDateTime endDate);

    @Query("SELECT a FROM AdvanceSalary a WHERE a.user.id = :userId AND a.isActive = true ORDER BY a.date DESC")
    List<AdvanceSalary> findByUserId(@Param("userId") Integer userId);

    @Query("SELECT a FROM AdvanceSalary a WHERE a.petrolPumpId = :petrolPumpId AND a.isActive = true ORDER BY a.date DESC")
    List<AdvanceSalary> findByPetrolPumpId(Integer petrolPumpId);

    @Query("SELECT a FROM AdvanceSalary a WHERE a.petrolPumpId = :petrolPumpId AND LOWER(a.status) = 'pending' AND a.isActive = true")
    List<AdvanceSalary> findByPetrolPumpIdAndStatusPending(Integer petrolPumpId);

    List<AdvanceSalary> findByUserIdAndPetrolPumpIdAndStatus(Integer userId, Integer petrolPumpId, String status);

    @Query("SELECT COALESCE(SUM(a.requestedAmount), 0) " +
            "FROM AdvanceSalary a " +
            "WHERE CAST(a.date AS date) = :date " +
            "AND a.petrolPumpId = :petrolPumpId")
    Double findTotalByDateAndPetrolPumpId(@Param("date") java.sql.Date date,
                                          @Param("petrolPumpId") Integer petrolPumpId);



}
