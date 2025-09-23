package com.efuel.repository;

import com.efuel.model.PetrolPumpDropDown;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface PetrolPumpDropDownRepository extends JpaRepository<PetrolPumpDropDown,Integer> {

    @Query("SELECT p FROM PetrolPumpDropDown p WHERE p.key = :key AND p.petrolPumpId = :petrolPumpId")
    Optional<PetrolPumpDropDown> findByKeyAndPetrolPumpId(@Param("key") String key, @Param("petrolPumpId") Integer petrolPumpId);

    @Modifying
    @Transactional
    @Query(value = "UPDATE petrol_pump_dropdown " +
            "SET value = :newValue " +
            "WHERE \"key\" = :key AND value = :oldValue AND petrol_pump_id = :pumpId", nativeQuery = true)
    void updateDropdownValueByKey(@Param("key") String key,
                                  @Param("oldValue") String oldValue,
                                  @Param("newValue") String newValue,
                                  @Param("pumpId") Integer pumpId);

    @Modifying
    @Transactional
    @Query(value = "DELETE FROM petrol_pump_dropdown WHERE \"key\" = :key AND value = :value AND petrol_pump_id = :pumpId", nativeQuery = true)
    void deleteDropdownValueByKeyAndPumpId(@Param("key") String key,
                                           @Param("value") String value,
                                           @Param("pumpId") Integer pumpId);

    @Query("SELECT p FROM PetrolPumpDropDown p WHERE p.key = :key AND p.petrolPumpId = :pumpId")
    Optional<PetrolPumpDropDown> findByKeyAndPumpId(@Param("key") String key, @Param("pumpId") Integer pumpId);

    List<PetrolPumpDropDown> findByPetrolPumpId(Integer petrolPumpId);
}
