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

//	@Query(value = "SELECT " + "du.id AS dispensing_unit_id, " + "du.unit_sno AS unit_serial_no, "
//			+ "du.unit_image AS dispensing_unit_image, " + "n.id AS nozzle_id, " + "n.nozzle_number AS nozzle_number, "
//			+ "n.fuel_type AS fuel_type " + "FROM dispensing_unit du "
//			+ "LEFT JOIN nozzle n ON du.id = n.dispensing_unit_id "
//			+ "WHERE du.petrol_pump_id = :petrolPumpId "
//            + "Order by n.nozzle_number", nativeQuery = true)

//    @Query(value = """
//    SELECT du.id,
//           du.unit_sno,
//           du.unit_image,
//           json_agg(
//               json_build_object(
//                   'nozzleId', n.id,
//                   'nozzleNumber', n.nozzle_number,
//                   'fuelType', n.fuel_type
//               ) ORDER BY n.nozzle_number
//           ) FILTER (WHERE n.id IS NOT NULL) AS nozzles
//    FROM dispensing_unit du
//    LEFT JOIN nozzle n ON du.id = n.dispensing_unit_id
//    WHERE du.petrol_pump_id = :petrolPumpId
//    GROUP BY du.id, du.unit_sno, du.unit_image
//    ORDER BY du.id
//    """, nativeQuery = true)
//	List<Object[]> findDispensingUnitWithNozzles(@Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
    SELECT DISTINCT du FROM DispensingUnit du
    LEFT JOIN FETCH du.nozzles n
    WHERE du.petrolPumpId = :petrolPumpId AND du.status = 'ACTIVE'
    ORDER BY du.id, n.nozzleNumber
    """)
    List<DispensingUnit> findByPetrolPumpIdWithNozzles(@Param("petrolPumpId") Integer petrolPumpId);




    @Query("SELECT d.unitSerialNo FROM DispensingUnit d WHERE d.petrolPumpId = :petrolPumpId AND d.status = 'ACTIVE'")
	List<String> findUnitSerialNosByPetrolPumpId(@Param("petrolPumpId") Integer petrolPumpId);

	@Query("SELECT new com.efuel.response.SalesCalculationNozzleResponse("
			+ "d.unitSerialNo, n.id, n.nozzleNumber , null, n.fuelType, f.price ) " + "FROM Nozzle n "
			+ "JOIN n.dispensingUnit d " + "JOIN FuelDetailsTable f ON f.fuelType = n.fuelType "
			+ "WHERE d.unitSerialNo = :dispensingUnitId AND d.petrolPumpId =:petrolPumpId and d.status = 'ACTIVE' and f.petrolPumpId =:petrolPumpId "
            + "ORDER BY n.nozzleNumber ASC")
	List<SalesCalculationNozzleResponse> getSalesCalculationNozzleDataByDispensingUnitId(
			@Param("dispensingUnitId") String dispensingUnitId, @Param("petrolPumpId") Integer petrolPumpId);

    @Query("""
            SELECT du FROM DispensingUnit du
            WHERE du.unitSerialNo = :dispensingUnitSerialNo AND du.petrolPumpId = :petrolPumpId AND du.status = 'ACTIVE'
            """)
    DispensingUnit findByUnitSerialNoAndPetrolPumpId(String dispensingUnitSerialNo, Integer petrolPumpId);
}
