package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.model.Tank;
import com.efuel.repository.TankRepository;
import com.efuel.service.TankService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class TankServiceImpl implements TankService {

	private final TankRepository tankRepository;

	@Override
	public Map<String, Object> getAllTankByFuelType(Integer petrolPumpId, String fuelType) {
		try {
			if (petrolPumpId == null || fuelType == null) {
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}
			List<Tank> tanks = tankRepository.findByPetrolPumpIdAndFuelType(petrolPumpId, fuelType);
			if (CollectionUtils.isNotEmpty(tanks)) {
				List<Integer> tankNameList = tanks.stream().map(Tank::getTankNumber).collect(Collectors.toList());
				return Map.of(EfuelConstants.MESSAGE, "All tank list of fule: " + fuelType, "tank_list", tankNameList,
						EfuelConstants.STATUS, EfuelConstants.SUCCESS, "tank_count", tankNameList.size());
			}
			throw new RuntimeException("No tanks are available");
		} catch (Exception e) {
			log.error("Error on getting tank details: {}", e.getMessage());
			throw e;
		}
	}
}
