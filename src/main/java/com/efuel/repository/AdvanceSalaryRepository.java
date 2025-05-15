package com.efuel.repository;

import com.efuel.model.AdvanceSalary;
import com.efuel.response.AdvanceSalaryResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.Date;
import java.util.List;
import java.util.Optional;

public interface AdvanceSalaryRepository extends JpaRepository<AdvanceSalary,Integer> {
    boolean existsByUserIdAndDate(Integer userId, Date requestedDate);

    @Query("SELECT a FROM AdvanceSalary a ORDER BY a.date DESC")
    Collection<Object> findAllOrderByDateDesc();

    Optional<AdvanceSalary> findByUserIdAndStatus(Integer userId, String pending);

    @Query("SELECT a FROM AdvanceSalary a WHERE FUNCTION('TO_CHAR', a.createdTime, 'YYYY-MM-DD') = :date AND a.petrolPumpId = :petrolPumpId AND a.status ='Approved'")
    List<AdvanceSalary> findByCreatedDate(@Param("date") String date, @Param("petrolPumpId") Integer petrolPumpId );

    List<AdvanceSalary> findByPetrolPumpIdAndStatus(Integer petrolPumpId, String approved);
}
