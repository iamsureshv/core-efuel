package com.efuel.repository;

import com.efuel.model.DensityRegisterNotificationSetting;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DensityRegisterNotificationSettingRepository extends JpaRepository<DensityRegisterNotificationSetting, Integer> {
    Optional<DensityRegisterNotificationSetting> findByPetrolPumpId(Integer petrolPumpId);

    List<DensityRegisterNotificationSetting> findByNotificationIntervalInDays(Integer days);
}
