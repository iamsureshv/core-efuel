package com.efuel.repository;

import com.efuel.model.Dip;
import com.google.api.gax.rpc.ServerStream;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface DipRepository extends JpaRepository<Dip, Integer> {
    List<Dip> findBySaleId(Integer saleId);

    @Query("SELECT d FROM Dip d JOIN Tank t ON d.tankId = t.id " +
            "WHERE FUNCTION('DATE', d.createdTime) = :saleDate " +
            "AND t.petrolPumpId = :petrolPumpId")
    List<Dip> findByDateAndPumpId(@Param("saleDate") String date,
                                  @Param("petrolPumpId") Integer pumpId);


}
