package com.efuel.repository;

import com.efuel.model.DispensingUnit;
import com.efuel.response.SalesCalculationNozzleResponse;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DispensingUnitRepository extends JpaRepository<DispensingUnit, Integer> {

	@Query(value = "SELECT " + "du.id AS dispensing_unit_id, " + "du.unit_sno AS unit_serial_no, "
			+ "du.unit_image AS dispensing_unit_image, " + "n.id AS nozzle_id, " + "n.nozzle_number AS nozzle_number, "
			+ "n.fuel_type AS fuel_type " + "FROM dispensing_unit du "
			+ "LEFT JOIN nozzle n ON du.id = n.dispensing_unit_id "
			+ "WHERE du.petrol_pump_id = :petrolPumpId "
            + "Order by n.nozzle_number", nativeQuery = true)
	List<Object[]> findDispensingUnitWithNozzles(@Param("petrolPumpId") Integer petrolPumpId);


	@Query("SELECT d.unitSerialNo FROM DispensingUnit d WHERE d.petrolPumpId = :petrolPumpId")
	List<String> findUnitSerialNosByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

	@Query("SELECT new com.efuel.response.SalesCalculationNozzleResponse("
			+ "d.unitSerialNo, n.id, n.nozzleNumber , null, n.fuelType, f.price ) " + "FROM Nozzle n "
			+ "JOIN n.dispensingUnit d " + "JOIN FuelDetailsTable f ON f.fuelType = n.fuelType "
			+ "WHERE d.unitSerialNo = :dispensingUnitId AND d.petrolPumpId =:petrolPumpId and f.petrolPumpId =:petrolPumpId")
	List<SalesCalculationNozzleResponse> getSalesCalculationNozzleDataByDispensingUnitId(
			@Param("dispensingUnitId") String dispensingUnitId, @Param("petrolPumpId") Integer petrolPumpId);

    DispensingUnit findByUnitSerialNoAndPetrolPumpId(String dispensingUnitSerialNo, Integer petrolPumpId);
}
