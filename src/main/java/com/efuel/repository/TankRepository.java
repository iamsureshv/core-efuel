package com.efuel.repository;

import com.efuel.model.Tank;
import com.efuel.response.TankFuelTypeResponse;
import com.efuel.response.TankResponse;
import com.google.api.gax.rpc.ServerStream;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TankRepository extends JpaRepository<Tank, Integer> {


    List<Tank> findByPetrolPumpIdAndFuelType(Integer petrolPumpId, String fuelType);

//    @Query("Select new com.efuel.response.TankFuelTypeResponse(t.fuelType, t.tankNumber) FROM Tank t " +
//            "Where t.petrolPumpId = :petrolPumpId ")
//    List<TankFuelTypeResponse> getAllTankAndFuelType(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("Select new com.efuel.response.TankFuelTypeResponse(fs.fuelType, fs.tankNumber) FROM FuelStock fs " +
            "Where fs.petrolPumpId = :petrolPumpId AND fs.status = 'ACTIVE' ")
    List<TankFuelTypeResponse> getAllTankAndFuelType(@Param("petrolPumpId") Integer petrolPumpId);


    @Query("SELECT t.tankNumber FROM Tank t WHERE t.petrolPumpId = :petrolPumpId")
    List<Integer> findTankNumbersByPumpId(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
            SELECT new com.efuel.response.TankResponse(t.tankNumber, t.fuelType)
            FROM Tank t
            WHERE t.petrolPumpId = :petrolPumpId
            ORDER BY t.tankNumber ASC
            """)
    List<TankResponse> findByPetrolPumpId(Integer petrolPumpId);
}
